extends SceneTree
## Fase 10e1 (Artista de Personagens): FOLHA do MESTRE IMPOSSÍVEL "O VIGIA E A SOMBRA" (opp_sec_mestre). Proposta A aprovada.
## Corpo, roupa, cores, proporção e sombra lilás = amostra aprovada (make_conceito_fase10e1_mestre.gd). Aqui: as POSES como
## dados (quadro de trabalho 220x156, chão 146, virado para a DIREITA; a folha espelha) e as pranchas.
## Modo "folha" (o padrão): a folha completa do mestre + a CAMADA DA SOMBRA, o JSON, o retrato, a silhueta e as pranchas.
## Modo "amostra" (etapa 1, aprovada): acabamento (antes x depois), ENTRADA e K.O.
## Rodar headless de uma pasta temporária com project.godot vazio:
##   godot --headless --path <tmp> --script <repo>/tools/art/make_sprites_fase10e1_mestre.gd -- <repo> [<saida>] [folha|amostra]
## Folha: grava em <saida>/assets/sprites/opponents/opp_sec_mestre/opp_sec_mestre_<ação>.png (mestre) e
## opp_sec_mestre_sombra_<ação>.png (sombra), assets/sprites/opponents/portrait_opp_sec_mestre(_silhouette).png,
## tools/art/fase10e1_mestre_sprites.json e docs/arte/mockups/fase10e1_mestre_folha_x3.png, _folha_1x.png, _folha_hangar.png.
## Amostra: docs/arte/mockups/fase10e1_mestre_entrada_ko(_x3).png e fase10e1_mestre_acabamento.png.
## Só cores da paleta do jogo, sem modulate. Nada no manifest.

const PIVO := Vector2i(100, 146)   # depois de espelhar (desenho: x 119) = sola, entre os pés

var L
var C
var R := ""

func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)

func com(P: Dictionary, over: Dictionary) -> Dictionary:
	var Q := P.duplicate(true)
	for k in over:
		Q[k] = over[k]
	return Q

# ================================================================================================ poses (virado p/ direita)
## pontos do corpo de cima (respiração, recuo): desloca ombros, mãos, peito, pescoço e cabeça
const CIMA := ["shN", "shF", "hN", "hF"]
func sobe(P0: Dictionary, d: Vector2) -> Dictionary:
	var P := P0.duplicate(true)
	for k in CIMA:
		P[k] = (P[k] as Vector2) + d
	var pe: Array = P.peito
	P.peito = [(pe[0] as Vector2) + d, pe[1], pe[2]]
	var pc: Array = P.pescoco
	P.pescoco = [(pc[0] as Vector2) + d, (pc[1] as Vector2) + d]
	P.cab = (P.cab as Vector2i) + Vector2i(int(d.x), int(d.y))
	return P

## desloca o corpo todo (menos os pés)
func move(P0: Dictionary, d: Vector2) -> Dictionary:
	var P := sobe(P0, d)
	for k in ["hip", "hipN", "hipF"]:
		P[k] = (P[k] as Vector2) + d
	var b: Array = P.barriga
	P.barriga = [(b[0] as Vector2) + d, b[1]]
	return P

func GUARDA(lanterna := false) -> Dictionary:
	return {
		"hip": V(118, 97), "hipN": V(122, 98), "hipF": V(114, 97),
		"fN": V(140, 141), "fF": V(97, 141),
		"peito": [V(120, 71), V(11, 10.5), -6.0], "barriga": [V(118, 85), V(9.5, 8.5)],
		"shN": V(125, 62), "shF": V(113, 61),
		"pescoco": [V(121, 58), V(123, 52)], "cab": Vector2i(112, 37), "head": "guarda",
		"hN": V(150, 63), "sN": -1.0, "maoN": "faca",
		"hF": V(135, 72), "sF": -1.0, "maoF": "punho", "lanterna": lanterna,
	}

## golpe forte: 3 quadros de ANTECIPAÇÃO (a lanterna acende no 1º: é aqui que a sombra começa a subir), o direto, a volta
func ARMA1() -> Dictionary:
	return {
		"hip": V(116, 97), "hipN": V(120, 98), "hipF": V(112, 97),
		"fN": V(140, 141), "fF": V(97, 141),
		"peito": [V(117, 71), V(11, 10.5), -2.0], "barriga": [V(116, 85), V(9.5, 8.5)],
		"shN": V(122, 62), "shF": V(110, 61),
		"pescoco": [V(118, 58), V(120, 52)], "cab": Vector2i(109, 37), "head": "guarda",
		"hN": V(132, 70), "sN": -1.0, "maoN": "punho",
		"hF": V(134, 64), "sF": -1.0, "maoF": "punho", "lanterna": true,
	}

func ARMA2() -> Dictionary:
	return {
		"hip": V(114, 98), "hipN": V(118, 99), "hipF": V(110, 98),
		"fN": V(140, 141), "fF": V(97, 141),
		"peito": [V(114, 72), V(11, 10.5), 0.0], "barriga": [V(114, 86), V(9.5, 8.5)],
		"shN": V(119, 63), "shF": V(107, 62),
		"pescoco": [V(115, 59), V(117, 53)], "cab": Vector2i(106, 38), "head": "golpe",
		"hN": V(123, 74), "sN": -1.0, "maoN": "punho",
		"hF": V(132, 63), "sF": -1.0, "maoF": "punho", "lanterna": true,
	}

## o pé da frente já desliza (começo do passo); o punho ainda carregado no quadril
func ARMA3() -> Dictionary:
	var P := move(ARMA2(), V(2, 0))
	P["fN"] = V(145, 141)
	P["hipN"] = (P.hipN as Vector2) + V(1, 0)
	return P

func GOLPE() -> Dictionary:
	return {
		"hip": V(124, 99), "hipN": V(128, 100), "hipF": V(120, 99),
		"fN": V(148, 141), "fF": V(97, 138), "calcF": 1.0,
		"peito": [V(127, 73), V(11, 10.5), -14.0], "barriga": [V(124, 87), V(9.5, 8.5)],
		"shN": V(133, 64), "shF": V(120, 62),
		"pescoco": [V(129, 60), V(132, 54)], "cab": Vector2i(121, 39), "head": "golpe",
		"hN": V(172, 63), "sN": -1.0, "maoN": "punho",
		"hF": V(123, 85), "sF": -1.0, "maoF": "punho", "lanterna": true,
	}

func RECUPERA() -> Dictionary:
	return {
		"hip": V(121, 98), "hipN": V(125, 99), "hipF": V(117, 98),
		"fN": V(144, 141), "fF": V(97, 141),
		"peito": [V(123, 72), V(11, 10.5), -10.0], "barriga": [V(121, 86), V(9.5, 8.5)],
		"shN": V(129, 63), "shF": V(117, 62),
		"pescoco": [V(125, 59), V(127, 53)], "cab": Vector2i(116, 38), "head": "guarda",
		"hN": V(156, 66), "sN": -1.0, "maoN": "punho",
		"hF": V(132, 74), "sF": -1.0, "maoF": "punho", "lanterna": true,
	}

## jab: a mão de faca vira punho e estica na altura do rosto
func ARMA_J() -> Dictionary:
	return com(sobe(GUARDA(), V(-1, 0)), {"hN": V(144, 64), "maoN": "punho"})

func JAB() -> Dictionary:
	var P := move(GUARDA(), V(2, 0))
	P["hN"] = V(165, 58)
	P["maoN"] = "punho"
	P["head"] = "golpe"
	P["shN"] = (P.shN as Vector2) + V(2, -1)
	return P

## a janela: de pé, mãos soltas, olhos fechados, esperando a sombra deitar
func JANELA() -> Dictionary:
	return {
		"hip": V(119, 94), "hipN": V(123, 95), "hipF": V(115, 94),
		"fN": V(133, 141), "fF": V(105, 141),
		"peito": [V(120, 68), V(11, 10.5), -2.0], "barriga": [V(119, 82), V(9.5, 8.5)],
		"shN": V(125, 59), "shF": V(114, 58),
		"pescoco": [V(121, 55), V(122, 49)], "cab": Vector2i(112, 34), "head": "fecha",
		"hN": V(131, 89), "sN": -1.0, "maoN": "solta",
		"hF": V(119, 89), "sF": -1.0, "maoF": "solta",
	}

func TOMOU(forte := false) -> Dictionary:
	if not forte:
		return {
			"giro": -6.0,
			"hip": V(116, 97), "hipN": V(120, 98), "hipF": V(112, 97),
			"fN": V(140, 141), "fF": V(97, 141),
			"peito": [V(116, 71), V(11, 10.5), -3.0], "barriga": [V(116, 85), V(9.5, 8.5)],
			"shN": V(121, 62), "shF": V(109, 62),
			"pescoco": [V(117, 58), V(117, 52)], "cab": Vector2i(107, 37), "head": "dor",
			"hN": V(144, 67), "sN": -1.0, "maoN": "punho",
			"hF": V(130, 73), "sF": -1.0, "maoF": "punho",
		}
	return {
		"giro": -11.0,
		"hip": V(114, 98), "hipN": V(118, 99), "hipF": V(110, 98),
		"fN": V(140, 141), "fF": V(96, 141),
		"peito": [V(112, 72), V(11, 10.5), -1.0], "barriga": [V(114, 86), V(9.5, 8.5)],
		"shN": V(117, 64), "shF": V(105, 64),
		"pescoco": [V(113, 60), V(112, 54)], "cab": Vector2i(102, 39), "head": "dor",
		"hN": V(140, 72), "sN": -1.0, "maoN": "solta",
		"hF": V(127, 77), "sF": -1.0, "maoF": "solta",
	}

func ESQUIVA(fundo := false) -> Dictionary:
	if not fundo:
		return {
			"giro": -14.0,
			"hip": V(114, 99), "hipN": V(118, 100), "hipF": V(110, 99),
			"fN": V(140, 141), "fF": V(97, 141),
			"peito": [V(111, 74), V(11, 10.5), -2.0], "barriga": [V(113, 87), V(9.5, 8.5)],
			"shN": V(115, 66), "shF": V(103, 66),
			"pescoco": [V(111, 62), V(110, 56)], "cab": Vector2i(100, 41), "head": "guarda",
			"hN": V(138, 66), "sN": -1.0, "maoN": "faca",
			"hF": V(126, 74), "sF": -1.0, "maoF": "punho",
		}
	return {
		"giro": -20.0,
		"hip": V(112, 102), "hipN": V(116, 103), "hipF": V(108, 102),
		"fN": V(140, 141), "fF": V(96, 141),
		"peito": [V(107, 78), V(11, 10.5), 0.0], "barriga": [V(110, 90), V(9.5, 8.5)],
		"shN": V(110, 71), "shF": V(98, 71),
		"pescoco": [V(105, 67), V(103, 61)], "cab": Vector2i(93, 46), "head": "guarda",
		"hN": V(133, 70), "sN": -1.0, "maoN": "faca",
		"hF": V(121, 79), "sF": -1.0, "maoF": "punho",
	}

## entrada: a RONDA (2 quadros em loop enquanto a tela anda com ele)
func RONDA(passo: int) -> Dictionary:
	var P := {
		"hip": V(117, 95), "hipN": V(121, 96), "hipF": V(113, 95),
		"peito": [V(119, 69), V(11, 10.5), -3.0], "barriga": [V(117, 83), V(9.5, 8.5)],
		"shN": V(124, 60), "shF": V(113, 59),
		"pescoco": [V(120, 56), V(122, 50)], "cab": Vector2i(111, 35), "head": "guarda",
		"hN": V(141, 80), "sN": -1.0, "maoN": "punho", "lanterna_mao": true, "lanterna": true, "lanterna_dir": V(1, 0.55),
		"hF": V(104, 84), "sF": -1.0, "maoF": "punho",
	}
	if passo == 0:
		P["fN"] = V(134, 141); P["fF"] = V(99, 138); P["calcF"] = 1.0
	else:
		P = com(P, {"fN": V(106, 138), "calcN": 1.0, "fF": V(128, 141)})
		P = move(P, V(0, -1))
	return P

func CUMPRIMENTA() -> Dictionary:
	return {
		"hip": V(118, 94), "hipN": V(122, 95), "hipF": V(114, 94),
		"fN": V(131, 141), "fF": V(105, 141),
		"peito": [V(120, 68), V(11, 10.5), -2.0], "barriga": [V(119, 82), V(9.5, 8.5)],
		"shN": V(125, 59), "shF": V(114, 58),
		"pescoco": [V(121, 55), V(123, 50)], "cab": Vector2i(112, 35), "head": "fecha",
		"hN": V(132, 41), "sN": -1.0, "maoN": "aba",
		"hF": V(119, 89), "sF": -1.0, "maoF": "solta",
	}

## K.O. 1: TOMOU. Acabamento: o ombro não fica quadrado (os braços abrem para os lados e para baixo, o ombro de cá desce e
## o braço nasce por baixo da manga), a cabeça vai para trás, o quepe voa.
func KO_TOMOU() -> Dictionary:
	return {
		"giro": -10.0,
		"hip": V(114, 97), "hipN": V(118, 98), "hipF": V(110, 97),
		"fN": V(138, 141), "fF": V(95, 141),
		"peito": [V(113, 72), V(11, 10.5), -2.0], "barriga": [V(114, 85), V(9.5, 8.5)],
		"shN": V(117, 64), "shF": V(106, 63),
		"pescoco": [V(113, 59), V(112, 53)], "cab": Vector2i(102, 38), "head": "tomou",
		"hN": V(141, 66), "sN": -1.0, "maoN": "solta",
		"hF": V(90, 72), "sF": 1.0, "maoF": "solta",
		"quepe": [V(92, 26), -35.0],
	}

func KO_JOELHOS(quepe := true) -> Dictionary:
	var P := {
		"giro": 10.0,
		"hip": V(115, 113), "hipN": V(119, 114), "hipF": V(111, 113),
		"fN": V(137, 141), "fF": V(99, 141), "calcF": 1.0,
		"peito": [V(121, 89), V(11, 10.5), 2.0], "barriga": [V(117, 102), V(9.5, 8.5)],
		"shN": V(127, 81), "shF": V(116, 79),
		"pescoco": [V(124, 77), V(127, 72)], "cab": Vector2i(117, 57), "head": "ko",
		"hN": V(134, 111), "sN": -1.0, "maoN": "solta",
		"hF": V(121, 112), "sF": -1.0, "maoF": "solta",
	}
	if quepe:
		P["quepe"] = [V(86, 82), 70.0]
	return P

func KO_SENTA(cab := "ko", quepe := true) -> Dictionary:
	var P := {
		"giro": -35.0,
		"hip": V(108, 136), "hipN": V(112, 137), "hipF": V(104, 136),
		"fN": V(150, 141), "fF": V(141, 141),
		"peito": [V(95, 114), V(11, 10.5), -6.0], "barriga": [V(101, 126), V(9.5, 8.5)],
		"shN": V(93, 104), "shF": V(84, 109),
		"pescoco": [V(88, 103), V(86, 98)], "cab": Vector2i(76, 81), "head": cab,
		"hN": V(126, 124), "sN": -1.0, "maoN": "solta",
		"hF": V(76, 141), "sF": 1.0, "maoF": "solta",
	}
	if quepe:
		P["quepe"] = [V(58, 141), 8.0]
	return P

## K.O. 4: DEITADO de costas, com a cabeça desenhada à mão para o chão
func KO_DEITADO(fim := false) -> Dictionary:
	var P := {
		"giro": -90.0,
		"hip": V(130, 137), "hipN": V(132, 136), "hipF": V(128, 138),
		"fN": V(175, 137), "fF": V(171, 140), "peN": -90.0, "peF": -90.0,
		"peito": [V(104, 135), V(11, 10.5), -6.0], "barriga": [V(118, 137), V(9.5, 8.5)],
		"shN": V(95, 131), "shF": V(94, 141),
		"pescoco": [V(91, 136), V(86, 136)], "cab": Vector2i(67, 130), "head": "deitado",
		"hN": V(118, 127), "sN": 1.0, "maoN": "solta",
		"hF": V(112, 145), "sF": 1.0, "maoF": "solta",
		"quepe": [V(48, 141), 4.0],
	}
	if fim:
		# a mão escorrega da barriga para a lona
		P["hN"] = V(112, 144)
		P["sN"] = -1.0
	return P

## NO CHÃO de costas (Por cima / Finalização): costas meio erguidas, joelhos para cima, os punhos em guarda, a cabeça
## erguida olhando quem está por cima
func CHAO() -> Dictionary:
	return {
		"giro": -65.0,
		"hip": V(126, 136), "hipN": V(128, 135), "hipF": V(124, 137),
		"fN": V(158, 141), "fF": V(151, 141),
		"peito": [V(103, 123), V(11, 10.5), -6.0], "barriga": [V(115, 131), V(9.5, 8.5)],
		"shN": V(97, 116), "shF": V(91, 125),
		"pescoco": [V(93, 117), V(89, 112)], "cab": Vector2i(79, 94), "head": "guarda",
		"hN": V(113, 99), "sN": -1.0, "maoN": "punho",
		"hF": V(104, 102), "sF": -1.0, "maoF": "punho",
	}

func CHAO_DANO(forte := false) -> Dictionary:
	var d := V(-2, 3) if forte else V(-1, 2)
	var P := sobe(CHAO(), d)
	P["head"] = "dor"
	P["hN"] = (P.hN as Vector2) + V(-3, 5)
	P["hF"] = (P.hF as Vector2) + V(-3, 5)
	return P

## soco de baixo: 3 quadros de antecipação (a lanterna acende no 1º), como o direto em pé
func CHAO_ARMA(k := 0) -> Dictionary:
	var P := com(CHAO(), {"lanterna": true})
	P["hN"] = [V(108, 106), V(104, 112), V(103, 114)][k]
	if k > 0:
		P["head"] = "golpe"
	if k == 2:
		P = sobe(P, V(-1, 1))
	return P

func CHAO_JANELA() -> Dictionary:
	var P := com(CHAO(), {"head": "fecha"})
	P["hN"] = (P.hN as Vector2) + V(-2, 8)
	P["hF"] = (P.hF as Vector2) + V(-2, 8)
	return P

func CHAO_SOCO() -> Dictionary:
	return com(CHAO(), {"hN": V(112, 83), "head": "golpe", "lanterna": true})

func CHAO_TAPA(baixo: bool) -> Dictionary:
	var P := com(CHAO(), {"head": "dor"})
	P["hN"] = V(118, 141) if baixo else V(110, 117)
	P["sN"] = -1.0
	return P

## PRESO no clinch: curvado para a frente, a cabeça baixa sob o braço do lutador, as mãos agarradas na cintura dele
func PRESO() -> Dictionary:
	return {
		"giro": 40.0,
		"hip": V(112, 96), "hipN": V(116, 97), "hipF": V(108, 96),
		"fN": V(134, 141), "fF": V(90, 141),
		"peito": [V(129, 78), V(11, 10.5), -6.0], "barriga": [V(120, 88), V(9.5, 8.5)],
		"shN": V(138, 73), "shF": V(129, 67),
		"pescoco": [V(138, 68), V(143, 64)], "cab": Vector2i(134, 47), "head": "golpe",
		"hN": V(160, 88), "sN": -1.0, "maoN": "punho",
		"hF": V(153, 82), "sF": -1.0, "maoF": "punho",
	}

## o gancho de baixo (para o eco da sombra no clinch)
func PRESO_GANCHO() -> Dictionary:
	return com(PRESO(), {"hN": V(166, 74), "lanterna": true})

## gancho no clinch: 3 quadros de antecipação (a lanterna acende no 1º)
func PRESO_ARMA(k := 0) -> Dictionary:
	var P := com(PRESO(), {"lanterna": true})
	P["hN"] = [V(152, 92), V(147, 97), V(146, 99)][k]
	if k > 0:
		P["head"] = "golpe"
	if k == 2:
		P = sobe(P, V(-1, 0))
	return P

func PRESO_JANELA() -> Dictionary:
	var P := com(PRESO(), {"head": "fecha"})
	P["hN"] = (P.hN as Vector2) + V(-3, 6)
	return P

func VITORIA(k: int) -> Dictionary:
	var P := {
		"hip": V(118, 94), "hipN": V(122, 95), "hipF": V(114, 94),
		"fN": V(130, 141), "fF": V(108, 141),
		"peito": [V(119, 68), V(11, 10.5), -1.0], "barriga": [V(118, 82), V(9.5, 8.5)],
		"shN": V(124, 59), "shF": V(113, 58),
		"pescoco": [V(120, 55), V(122, 49)], "cab": Vector2i(111, 34), "head": "guarda",
		"hN": V(110, 84), "sN": 1.0, "maoN": "punho",
		"hF": V(107, 82), "sF": 1.0, "maoF": "punho",
	}
	if k == 1:
		P = sobe(P, V(1, 1))
		P["head"] = "fecha"
	elif k == 2:
		# acende a lanterna e aponta para a própria sombra no chão, atrás dele: "obrigado, parceira"
		P = com(P, {"hN": V(112, 70), "sN": 1.0, "lanterna_mao": true, "lanterna": true, "lanterna_dir": V(-0.55, 1),
			"head": "fecha"})
	return P

# ================================================================================================ a camada da sombra
const PIV_D := Vector2(119, 146)   # pivô no desenho
const ESC := 1.12

## [pose, dx, k, vazio, estica, alvo (ponto do golpe no desenho, ou null), eco (rastro)]
func S(P: Dictionary, dx: float, k: float, vazio := 0.0, estica := 1.0, alvo = null, eco := false, poca := 1.0) -> Array:
	return [P, dx, k, vazio, estica, alvo, eco, poca]

## desenha um quadro da sombra; devolve [imagem espelhada, punho no desenho ou null]
func quadro_sombra(sd: Array) -> Array:
	var Q: Dictionary = C.escala_pose(sd[0], ESC, PIV_D)
	Q["estica"] = sd[4]
	var dx: float = sd[1]
	if sd[5] != null:
		Q["hN"] = (sd[5] as Vector2) - V(dx, 0)
	var m: PackedByteArray = C.mascara(Q)
	var aN: Array = C.ult.aN
	var d: Vector2 = ((aN[1] as Vector2) - (aN[0] as Vector2)).normalized()
	var punho: Vector2 = (aN[1] as Vector2) + d * 3.0 + V(dx, 0)
	var im: Image = C.sombra(m, dx, sd[2], PIV_D.x, sd[3], sd[7])
	if sd[6]:
		C.eco_fx(im, punho)
	return [C.flipped(im), punho]

# ================================================================================================ quadro = sombra + mestre
## a sombra (camada própria) parada no chão: a projeção da pose, deitada atrás dele
func sombra_deitada(P: Dictionary, k := 0.16, dx := -4.0) -> Image:
	var piv := V(119, C.GY)
	var Q: Dictionary = C.escala_pose(P, 1.12, piv)
	var m: PackedByteArray = C.mascara(Q)
	return C.sombra(m, dx, k, piv.x)

func gerar(P: Dictionary) -> Image:
	C.build(P)
	return C.flipped(C.render())

func gerar_com_sombra(P: Dictionary) -> Image:
	var sh: Image = sombra_deitada(P)
	C.build(P)
	return C.flipped(C.compor(sh, C.render()))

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

func conferir(fr: Array, nomes: Array) -> void:
	var pal := {}
	for kk in L.PAL_HEX:
		if not (kk as String).begins_with("f"):
			pal[L.PAL_HEX[kk]] = true
	for k in fr.size():
		var im0: Image = fr[k]
		for y in im0.get_height():
			for x in im0.get_width():
				var c := im0.get_pixel(x, y)
				if c.a > 0.0 and not pal.has(c.to_html(false)):
					print("AVISO cor fora da paleta em ", nomes[k], " ", x, ",", y)
					return

func altura(im: Image) -> int:
	return C.GY - C.bbox(im).position.y + 1

# ================================================================================================ amostra (etapa 1)
func amostra(out: String, mock: String, dbg: bool) -> void:
	var W: int = C.W
	var H: int = C.H
	var GY: int = C.GY
	var ent := [RONDA(0), RONDA(1), CUMPRIMENTA(), GUARDA()]
	var ent_n := ["RONDA 1", "RONDA 2", "CUMPRIMENTA", "GUARDA"]
	var ko := [KO_TOMOU(), KO_JOELHOS(), KO_SENTA(), KO_DEITADO()]
	var ko_n := ["TOMOU", "JOELHOS CEDEM", "SENTA", "NO CHÃO"]
	var fe := []
	var fk := []
	for P in ent:
		fe.append(gerar_com_sombra(P))
	for P in ko:
		fk.append(gerar_com_sombra(P))
	conferir(fe + fk, ent_n + ko_n)
	print("guarda: ", altura(gerar(GUARDA())), " px")

	# ------------------------------------------------------------------- 3x: duas fileiras, recorte comum por fileira
	var rows := []
	for row in 2:
		var frs: Array = fe if row == 0 else fk
		var u := Rect2i()
		for k in 4:
			var b: Rect2i = C.bbox(frs[k])
			u = b if k == 0 else u.merge(b)
		u = u.grow(4)
		u.size.y = GY + 4 - u.position.y
		rows.append(u)
	var wmax := 0
	for row in 2:
		wmax = maxi(wmax, 4 * ((rows[row] as Rect2i).size.x * 3 + 6))
	var hsum := 0
	for row in 2:
		hsum += (rows[row] as Rect2i).size.y * 3 + 18
	var x3 := Image.create_empty(wmax + 6, hsum + 6, false, Image.FORMAT_RGBA8)
	x3.fill(L.col("d1"))
	var y0 := 4
	for row in 2:
		var frs: Array = fe if row == 0 else fk
		var nms: Array = ent_n if row == 0 else ko_n
		var u: Rect2i = rows[row]
		for k in 4:
			var xx := 6 + k * (u.size.x * 3 + 6)
			var c3 := cartao(frs[k], u, 3)
			for d in range(-3, 4):
				var px := (PIVO.x - u.position.x) * 3 + 1 + d
				if px >= 0 and px < c3.get_width():
					c3.set_pixel(px, (GY + 2 - u.position.y) * 3 + 1, L.col("y1"))
			blit(x3, c3, xx, y0 + 12)
			txt(x3, "3X %s %d - %s" % ["ENTRADA" if row == 0 else "K.O.", k + 1, nms[k]], xx + 2, y0 + 2, "y1")
		y0 += u.size.y * 3 + 18
	x3.save_png(mock + "fase10e1_mestre_entrada_ko_x3.png")

	# ------------------------------------------------------------------- 1x: as duas sequências e no hangar
	var hangar0 := Image.load_from_file(R + "docs/arte/mockups/fase10d_arena_b_hangar_sem_urso.png")
	hangar0.convert(Image.FORMAT_RGBA8)
	var cx := 360
	var feet_y := 318
	var b := Image.create_empty(640, 360, false, Image.FORMAT_RGBA8)
	b.fill(L.col("d1"))
	L.text(b, "10E1 - O VIGIA: AMOSTRA DA ENTRADA (A RONDA) E DO K.O. - 1X, VIRADO PARA A ESQUERDA", 6, 4, "y1", 1, "ink")
	for row in 2:
		var frs: Array = fe if row == 0 else fk
		var nms: Array = ent_n if row == 0 else ko_n
		var yy0 := 14 + row * 173
		var ph := 169
		L.R(b, 4, yy0, 380, ph, "b0")
		var chao := yy0 + ph - 12
		L.R(b, 4, chao + 1, 380, ph - (chao + 1 - yy0), "d1")
		txt(b, "ENTRADA" if row == 0 else "K.O.", 8, yy0 + 3, "y1")
		var larg := 0
		var bbs := []
		for k in 4:
			var bb: Rect2i = C.bbox(frs[k])
			# a sombra deitada passa do quadro do vizinho: na tira 1x corta 30 px atrás dele
			bb.size.x = mini(bb.size.x, PIVO.x + 36 - bb.position.x)
			bbs.append(bb)
			larg += bb.size.x
		var gap := (370 - larg) / 5
		var xx := 4 + gap
		for k in 4:
			var fr: Image = frs[k]
			var bb: Rect2i = bbs[k]
			blit_r(b, fr, bb, xx, chao - (GY - bb.position.y))
			var s: String = nms[k]
			txt(b, s, xx + bb.size.x / 2 - L.text_w(s) / 2, chao + 2, "cream")
			xx += bb.size.x + gap
		var hg: Image = hangar0.duplicate()
		var fr2: Image = frs[0] if row == 0 else frs[3]
		blit(hg, fr2, cx - PIVO.x, feet_y - GY)
		blit_r(b, hg, Rect2i(cx - 130, feet_y + 12 - ph, 248, ph), 388, yy0)
		var et := "NO HANGAR: RONDA" if row == 0 else "NO HANGAR: NO CHÃO"
		L.R(b, 388, yy0, L.text_w(et) + 6, 11, "ink")
		txt(b, et, 391, yy0 + 2, "y1")
	b.save_png(mock + "fase10e1_mestre_entrada_ko.png")

	# ------------------------------------------------------------------- acabamento: guarda aprovada x guarda nova
	var ap := Image.load_from_file(R + "docs/arte/mockups/fase10e1_mestre_amostra_x3.png")
	ap.convert(Image.FORMAT_RGBA8)
	var fundo: Color = L.col("d1")
	var xe := 6
	while xe < ap.get_width() and ap.get_pixel(xe, 60) != fundo:
		xe += 1
	var antes := ap.get_region(Rect2i(6, 16, xe - 6, ap.get_height() - 16))
	var nova: Image = fe[3]
	var bbn: Rect2i = C.bbox(nova).grow(5)
	var u2 := Rect2i(bbn.position.x, 0, antes.get_width() / 3, 0)
	u2.position.y = GY + 5 - antes.get_height() / 3
	u2.size.y = antes.get_height() / 3
	var depois := cartao(nova, u2, 3)
	# rostos 8x (antes: o rosto da amostra aprovada; depois: o novo)
	var M0 = load(R + "tools/art/mestre10e1_lib.gd").new(L)
	M0.build("A", {
		"hip": V(118, 97), "hipN": V(122, 98), "hipF": V(114, 97), "fN": V(140, 141), "fF": V(97, 141),
		"peito": [V(120, 71), V(11, 10.5), -6.0], "barriga": [V(118, 85), V(9.5, 8.5)],
		"shN": V(125, 62), "shF": V(113, 61), "pescoco": [V(121, 58), V(123, 52)], "cab": Vector2i(112, 37),
		"hN": V(150, 63), "sN": -1.0, "maoN": "faca", "hF": V(135, 72), "sF": -1.0, "maoF": "punho"})
	var velho: Image = M0.flipped(M0.render())
	var rr := Rect2i(C.W - 1 - 140, 34, 34, 30)
	var f0: Image = C.scaled(velho.get_region(rr), 6)
	C.build(GUARDA())
	var f1: Image = C.scaled(C.flipped(C.render()).get_region(rr), 6)
	var aw := antes.get_width() + depois.get_width() + 18
	var ac := Image.create_empty(aw, maxi(antes.get_height(), depois.get_height()) + 20 + f0.get_height() + 16, false, Image.FORMAT_RGBA8)
	ac.fill(fundo)
	blit(ac, antes, 6, 16)
	blit(ac, depois, antes.get_width() + 12, 16)
	txt(ac, "ANTES (AMOSTRA APROVADA) 3X", 8, 4, "g3")
	txt(ac, "DEPOIS (SÓ ACABAMENTO) 3X", antes.get_width() + 14, 4, "y1")
	var fy := 16 + maxi(antes.get_height(), depois.get_height()) + 14
	blit(ac, f0, 6, fy)
	blit(ac, f1, antes.get_width() + 12, fy)
	txt(ac, "ROSTO 6X - ANTES", 8, fy - 11, "g3")
	txt(ac, "ROSTO 6X - DEPOIS", antes.get_width() + 14, fy - 11, "y1")
	ac.save_png(mock + "fase10e1_mestre_acabamento.png")
	if dbg:
		for k in 4:
			C.scaled(fe[k], 4).save_png(out + "dbg_e%d.png" % k)
			C.scaled(fk[k], 4).save_png(out + "dbg_k%d.png" % k)

# ================================================================================================ folha completa
const OPP := "opp_sec_mestre"
const ALVO_FORTE := Vector2(176, 63)   # onde o direto dele bate (desenho): o eco da sombra bate no MESMO ponto
const ALVO_JAB := Vector2(169, 58)
const ALVO_CHAO := Vector2(114, 80)
const ALVO_CLINCH := Vector2(168, 72)

func faixas() -> Array:
	# [ação, quadros, fps, loop, extras]
	var G := GUARDA()
	return [
		["idle", [G, sobe(G, V(0, 1)), G, sobe(G, V(0, 1))], 5.0, true, {"sb": ["guarda"],
			"note": "O VIGIA em guarda: mão da frente aberta de faca, a de trás fechada no queixo; respira (os ombros descem 1 px). A lanterna do cinto APAGADA: apagada = nada vem."}],
		["heavy", [ARMA1(), ARMA2(), ARMA3(), GOLPE(), RECUPERA()], 10.0, false, {"hit_frame": 3,
			"sb": ["arma_1", "arma_2", "arma_3", "direto", "recupera"],
			"note": "Direto longo com 3 quadros de ANTECIPAÇÃO. Quadro 0: a lanterna do cinto ACENDE e a sombra começa a subir (sombra_rise junto). Contato no quadro 3 (0,3 s depois do início). O eco da sombra bate 0,5 s depois do contato."}],
		["jab", [ARMA_J(), JAB(), ARMA_J()], 12.0, false, {"hit_frame": 1, "sb": ["arma_jab", "jab", "volta_jab"],
			"note": "Golpe rápido da mão da frente (a faca vira punho). SEM ECO: a lanterna NÃO acende e a sombra fica deitada (o sinal só existe para o golpe forte, e nunca mente)."}],
		["echo_wait", [GUARDA(true), sobe(GUARDA(true), V(0, 1))], 5.0, true, {"sb": ["espera_eco"],
			"note": "Depois do golpe, ele volta à guarda e ESPERA o eco: mesma guarda, a lanterna ACESA. Loop enquanto a sombra está de pé e bate."}],
		["window", [JANELA(), sobe(JANELA(), V(0, 1))], 3.0, true, {"sb": ["janela"],
			"note": "A JANELA: a sombra voltou ao chão; ele fica de pé, mãos soltas, olhos fechados, a lanterna apagada. Guarda aberta: é a hora de bater."}],
		["hit", [TOMOU(), TOMOU(true), sobe(G, V(-1, 0))], 12.0, false, {"sb": ["tomou_a", "tomou_b", "volta"]}],
		["dodge", [ESQUIVA(), ESQUIVA(true), ESQUIVA()], 10.0, false, {"sb": ["esquiva_a", "esquiva_b", "esquiva_c"],
			"note": "Esquiva para trás, curto: o tronco recua e desce, a mão de faca continua apontada."}],
		["fall", [com(TOMOU(true), {"giro": -16.0}), KO_SENTA("dor", false), CHAO()], 10.0, false, {"ground_frame": 1,
			"sb": ["cai", "senta", "chao_caiu"], "note": "Caído (knockdown): tomba e senta, o quepe fica na cabeça; termina de costas em guarda (ground_bottom_idle)."}],
		["ground_bottom_idle", [CHAO(), sobe(CHAO(), V(0, 1))], 4.0, true, {"sb": ["chao"],
			"note": "No chão de costas (Por cima / Finalização): costas meio erguidas, joelhos para cima, punhos em guarda, a cabeça erguida olhando quem está por cima."}],
		["ground_hit", [CHAO_DANO(), CHAO_DANO(true), CHAO()], 12.0, false, {"sb": ["chao_dano_a", "chao_dano_b", "chao_volta"],
			"note": "Leva golpe no chão: a cabeça afunda na lona e os punhos cedem; volta."}],
		["ground_punch", [CHAO_ARMA(0), CHAO_ARMA(1), CHAO_ARMA(2), CHAO_SOCO(), com(CHAO(), {"lanterna": true})], 10.0, false,
			{"hit_frame": 3, "sb": ["chao_arma_1", "chao_arma_2", "chao_arma_3", "chao_soco", "chao_volta2"],
			"note": "Soco de baixo, reto para cima, com os MESMOS tempos do heavy: a lanterna acende no quadro 0 (sombra_rise_ground junto), contato no quadro 3 (0,3 s)."}],
		["ground_jab", [com(CHAO_ARMA(0), {"lanterna": false}), com(CHAO_ARMA(1), {"lanterna": false}), com(CHAO_ARMA(2), {"lanterna": false}),
			com(CHAO_SOCO(), {"lanterna": false}), CHAO()], 10.0, false, {"hit_frame": 3,
			"sb": ["chao_jab_1", "chao_jab_2", "chao_jab_3", "chao_jab", "chao_jab_volta"],
			"note": "Jab no chão: o mesmo soco de baixo, com a lanterna APAGADA em todos os quadros e a sombra parada (sombra_idle_ground). Sem sinal e sem eco."}],
		["echo_wait_ground", [com(CHAO(), {"lanterna": true}), sobe(com(CHAO(), {"lanterna": true}), V(0, 1))], 5.0, true,
			{"sb": ["chao_espera_eco"], "note": "No chão, esperando o eco: a guarda de chão com a lanterna acesa."}],
		["window_ground", [CHAO_JANELA(), sobe(CHAO_JANELA(), V(0, 1))], 3.0, true, {"sb": ["chao_janela"],
			"note": "A JANELA no chão: a sombra deitou de novo; ele fecha os olhos e baixa os punhos."}],
		["tap_out", [CHAO_TAPA(false), CHAO_TAPA(true), CHAO_TAPA(false), CHAO_TAPA(true), CHAO_TAPA(false), CHAO_TAPA(true)], 10.0, false,
			{"sb": ["desiste"], "note": "Desiste (Finalização): de costas, bate a mão na lona três vezes (quadros 1, 3 e 5: som na lona)."}],
		["held_clinch", [PRESO(), sobe(PRESO(), V(1, 0)), sobe(PRESO(), V(0, 1)), sobe(PRESO(), V(-1, 0))], 8.0, true, {"sb": ["preso"],
			"note": "Preso no clinch: curvado para a frente, a cabeça baixa debaixo do braço do lutador, as mãos agarradas na cintura dele; se debate 1 px."}],
		["hit_clinch", [sobe(com(PRESO(), {"head": "dor"}), V(-2, 2)), sobe(com(PRESO(), {"head": "dor"}), V(-1, 1)), PRESO()], 12.0, false,
			{"sb": ["preso_dano_a", "preso_dano_b", "preso_volta"], "note": "Leva golpe preso: o corpo afunda e recua 2 px; volta ao preso."}],
		["clinch_punch", [PRESO_ARMA(0), PRESO_ARMA(1), PRESO_ARMA(2), PRESO_GANCHO(), com(PRESO(), {"lanterna": true})], 10.0, false,
			{"hit_frame": 3, "sb": ["preso_arma_1", "preso_arma_2", "preso_arma_3", "preso_gancho", "preso_volta3"],
			"note": "Gancho curto preso no clinch, com os MESMOS tempos do heavy: a lanterna acende no quadro 0 (sombra_rise_clinch junto), contato no quadro 3 (0,3 s)."}],
		["clinch_jab", [com(PRESO_ARMA(0), {"lanterna": false}), com(PRESO_ARMA(1), {"lanterna": false}), com(PRESO_ARMA(2), {"lanterna": false}),
			com(PRESO_GANCHO(), {"lanterna": false}), PRESO()], 10.0, false, {"hit_frame": 3,
			"sb": ["preso_jab_1", "preso_jab_2", "preso_jab_3", "preso_jab", "preso_jab_volta"],
			"note": "Jab no clinch: o mesmo gancho curto, com a lanterna APAGADA em todos os quadros e a sombra parada (sombra_idle_clinch). Sem sinal e sem eco."}],
		["echo_wait_clinch", [com(PRESO(), {"lanterna": true}), sobe(com(PRESO(), {"lanterna": true}), V(1, 0))], 5.0, true,
			{"sb": ["preso_espera_eco"], "note": "Preso, esperando o eco: a lanterna acesa."}],
		["window_clinch", [PRESO_JANELA(), sobe(PRESO_JANELA(), V(0, 1))], 3.0, true, {"sb": ["preso_janela"],
			"note": "A JANELA no clinch: a sombra deitou; ele fecha os olhos e afrouxa a pegada."}],
		["ko", [KO_TOMOU(), KO_JOELHOS(), KO_SENTA(), KO_DEITADO(), KO_DEITADO(true)], 8.0, false,
			{"ground_frame": 3, "hold_last": true, "sb": ["ko_tomou", "ko_joelhos", "ko_senta", "ko_chao", "ko_fim"],
			"note": "K.O.: o quepe voa, os joelhos cedem, senta e deita de costas; o quepe cai ao lado da cabeça. A lanterna apaga."}],
		["entrance", [RONDA(0), RONDA(1)], 4.0, true, {"sb": ["ronda"],
			"note": "Entrada, A RONDA: entra andando devagar (a UI anda com o sprite) com a lanterna acesa na mão apontando a lona e a outra mão nas costas. Loop de 2 quadros. Depois, 'land'."}],
		["land", [CUMPRIMENTA(), CUMPRIMENTA(), G], 4.0, false, {"sb": ["cumprimenta", "cumprimenta_b", "guarda_entrada"],
			"note": "Chegou: para, guarda a lanterna apagada no cinto e leva dois dedos à aba do quepe, de olhos fechados (quadros 0 e 1); depois a guarda. Sem tremida: ele chega andando, não caindo."}],
		["victory", [VITORIA(0), VITORIA(1), VITORIA(2), VITORIA(1)], 4.0, true, {"sb": ["vitoria"],
			"note": "Comemoração, séria: mãos nas costas, um aceno de cabeça; no quadro 2 acende a lanterna e aponta para a própria sombra no chão ('obrigado, parceira')."}],
	]

## a SOMBRA: camada própria, mesmo quadro e mesmo pivô da folha do mestre, desenhada ATRÁS dele
func faixas_sombra() -> Array:
	var out := []
	# [sufixo, pose parada, pose armada, pose do golpe, alvo, nome do estado, faixas do mestre que ela acompanha]
	var estados := [
		["", GUARDA(), ARMA2(), GOLPE(), ALVO_FORTE, "de pé", "idle, hit, dodge, jab, entrance, land, victory, ko"],
		["_ground", CHAO(), CHAO_ARMA(1), CHAO_SOCO(), ALVO_CHAO, "no chão", "ground_bottom_idle, ground_hit, tap_out, fall"],
		["_clinch", PRESO(), PRESO_ARMA(1), PRESO_GANCHO(), ALVO_CLINCH, "no clinch", "held_clinch, hit_clinch"],
	]
	for e in estados:
		var suf: String = e[0]
		var P0: Dictionary = e[1]
		var Pb := sobe(P0, V(0, 1))
		var golpe_m: String = {"": "heavy", "_ground": "ground_punch", "_clinch": "clinch_punch"}[suf]
		out.append(["sombra_idle" + suf, [S(P0, -4, 0.16), S(Pb, -4, 0.16)], 5.0, true, {},
			"Deitada no chão, atrás dele (%s), com a poça ligando os pés. Fica por baixo de: %s." % [e[5], e[6]]])
		out.append(["sombra_rise" + suf, [S(P0, -6, 0.30), S(P0, -10, 0.55), S(P0, -14, 0.80), S(P0, -16, 1.0)], 10.0, false, {},
			"SOBE (%s): começa JUNTO com o quadro 0 do %s (a lanterna acende). 4 quadros a 10 fps = 0,4 s. É o SINAL." % [e[5], golpe_m]])
		out.append(["sombra_hold" + suf, [S(P0, -16, 1.0), S(Pb, -16, 1.0)], 10.0, true, {},
			"De pé (%s), esperando a vez: loop de 0,4 s a 0,7 s." % e[5]])
		out.append(["sombra_echo" + suf, [S(e[2], -16, 1.0), S(e[3], -16, 1.0, 0.0, 1.4 if suf == "" else 1.3, e[4], true), S(e[2], -16, 0.9)],
			10.0, false, {"hit_frame": 1},
			"O ECO (%s): o mesmo golpe, com o braço esticado até o MESMO ponto do golpe dele. Começa em 0,7 s; contato no quadro 1 = 0,8 s (0,5 s depois do golpe dele, 0,8 s depois do sinal)." % e[5]])
		out.append(["sombra_sink" + suf, [S(P0, -11, 0.60, 0.10), S(P0, -7, 0.35, 0.25), S(P0, -4, 0.16, 0.10)], 10.0, false, {},
			"VOLTA AO CHÃO (%s): de 1,0 s a 1,3 s. A janela (window%s do mestre) vai de 0,8 s a 1,3 s; no fim deste quadro 2 a sombra volta ao sombra_idle%s." % [e[5], suf, suf]])
	# vinheta (moment shadow_bow_entrance, passo shadow_bow): depois do sombra_rise, a sombra de pé leva dois dedos à aba
	# do quepe ANTES dele (a mesma pose do cumprimento dele, na forma da sombra)
	var bow0 := com(CUMPRIMENTA(), {"hN": V(134, 50), "maoN": "punho"})
	out.append(["sombra_bow", [S(bow0, -16, 1.0), S(CUMPRIMENTA(), -16, 1.0)], 4.0, false, {},
		"Vinheta (shadow_bow_entrance, passo shadow_bow, t = 1,9 s): depois do sombra_rise, a sombra de pé leva dois dedos à aba do quepe (quadro 1 = o cumprimento; segura até o mestre cumprimentar). Depois volta pelo sombra_sink."])
	out.append(["sombra_echo_jab", [S(ARMA_J(), -16, 1.0), S(JAB(), -16, 1.0, 0.0, 1.4, ALVO_JAB, true), S(ARMA_J(), -16, 1.0)], 12.0, false,
		{"hit_frame": 1}, "RESERVA, SEM USO (design 10e1 §12.3): o jab NÃO tem eco. Fica na folha como o jab da PRENSA."])
	return out

func rel(p: Vector2) -> Array:
	return [int(round(C.W - 1 - p.x)) - PIVO.x, int(round(p.y)) - PIVO.y]

func folha(out: String, mock: String) -> void:
	var W: int = C.W
	var H: int = C.H
	var GY: int = C.GY
	var dir := out + "assets/sprites/opponents/" + OPP + "/"
	DirAccess.make_dir_recursive_absolute(dir)
	var reg := {"_sobre": "Fase 10e1 (Artista de Personagens): registro das folhas do MESTRE IMPOSSÍVEL 'O VIGIA E A SOMBRA' (" + OPP + ") para o UI/UX copiar no manifest (sprites.<chave>). Gerado por tools/art/make_sprites_fase10e1_mestre.gd + vigia10e1_lib.gd. Quadro 220x156, pivô (100,146) = sola entre os pés; virado para a ESQUERDA. hit_point, hands e head_at relativos ao pivô, já virados. hand_front = a mão de cá (a do direto, a de faca na guarda); hand_back = a de trás. A SOMBRA é uma CAMADA PRÓPRIA (faixas opp_sec_mestre_sombra_*): MESMO quadro e MESMO pivô, desenhada ATRÁS do mestre, na mesma posição; a tela escolhe a faixa da sombra e o tempo do eco (ver _tempos e _camada_sombra). NÃO foi registrado no manifest.", "sprites": {}}
	var sbm := {}
	var todas := []
	var nomes := []
	var linhas := []
	var sombra_idle_fr: Image = null
	# ---- mestre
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
			var aN: Array = C.ult.aN
			var aF: Array = C.ult.aF
			var dN: Vector2 = ((aN[1] as Vector2) - (aN[0] as Vector2)).normalized()
			var dF: Vector2 = ((aF[1] as Vector2) - (aF[0] as Vector2)).normalized()
			hands.append({"hand_front": rel((aN[1] as Vector2) + dN * 2.5), "hand_back": rel((aF[1] as Vector2) + dF * 2.5)})
			var hr: Rect2i = C.head_rect
			heads.append(rel(Vector2(hr.position) + Vector2(hr.size) * 0.5))
			var sb: Rect2i = C.bbox(C.flipped(C.silhueta()))
			alts.append(GY - sb.position.y + 1)
			hitp.append(rel((aN[1] as Vector2) + dN * 6.0))
		var strip := Image.create_empty(W * frs.size(), H, false, Image.FORMAT_RGBA8)
		for k in frs.size():
			blit(strip, frs[k], k * W, 0)
		strip.save_png(dir + "%s_%s.png" % [OPP, act])
		var e := {"action": act, "facing": "esquerda", "file": "res://assets/sprites/opponents/%s/%s_%s.png" % [OPP, OPP, act],
			"frame_size": [W, H], "frames": frs.size(), "fps": f[2], "pivot": [PIVO.x, PIVO.y], "loop": f[3],
			"hands": hands, "head_at": heads, "body_height_px": alts,
			"shadow_layer": "%s_sombra_%s" % [OPP, sombra_de(act)]}
		for k in ["hit_frame", "ground_frame", "hold_last", "note"]:
			if ex.has(k):
				e[k] = ex[k]
		if ex.has("hit_frame"):
			e["hit_point"] = hitp[int(ex.hit_frame)]
			e["hit_point_note"] = "Ponto do contato relativo ao pivô (já no lado certo). fx_fight_hit/crit aqui."
		reg.sprites["%s_%s" % [OPP, act]] = e
		var sbl: Array = ex.get("sb", [])
		for k3 in sbl.size():
			sbm[sbl[k3]] = {"sprite": "%s_%s" % [OPP, act], "frame": (k3 if sbl.size() > 1 else -1)}
		todas.append_array(frs)
		for k in frs.size():
			nomes.append("%s %d" % [act, k])
		linhas.append([act, frs, alts, ex, f[2]])
	# ---- sombra (camada própria)
	var linhas_s := []
	var fr_s := {}
	for f in faixas_sombra():
		var act: String = f[0]
		var frs := []
		var punhos := []
		for sd in f[1]:
			var q: Array = quadro_sombra(sd)
			frs.append(q[0])
			punhos.append(rel(q[1]))
		fr_s[act] = frs
		var strip := Image.create_empty(W * frs.size(), H, false, Image.FORMAT_RGBA8)
		for k in frs.size():
			blit(strip, frs[k], k * W, 0)
		strip.save_png(dir + "%s_%s.png" % [OPP, act])
		var ex: Dictionary = f[4]
		var e := {"action": act, "layer": "sombra (atrás do mestre)", "facing": "esquerda",
			"file": "res://assets/sprites/opponents/%s/%s_%s.png" % [OPP, OPP, act],
			"frame_size": [W, H], "frames": frs.size(), "fps": f[2], "pivot": [PIVO.x, PIVO.y], "loop": f[3], "note": f[5]}
		if ex.has("hit_frame"):
			e["hit_frame"] = ex.hit_frame
			e["hit_point"] = punhos[int(ex.hit_frame)]
			e["hit_point_note"] = "Ponto do contato do ECO relativo ao pivô do mestre (já no lado certo): o mesmo lugar do golpe dele. fx_fight_hit aqui, na cor da sombra se houver."
		reg.sprites["%s_%s" % [OPP, act]] = e
		todas.append_array(frs)
		for k in frs.size():
			nomes.append("%s %d" % [act, k])
		linhas_s.append([act, frs, ex, f[2]])
	conferir(todas, nomes)
	reg["storyboard_poses"] = sbm
	reg["_camada_sombra"] = "DECISÃO (aprovada pelo dono): a sombra é uma camada separada para a TELA controlar o tempo do eco sem mudar a folha. Desenhar o sprite da sombra ANTES do mestre, na mesma posição e com o mesmo pivô (100,146) e o mesmo flip. Cada faixa do mestre diz em 'shadow_layer' qual sombra fica por baixo quando nada está acontecendo. Durante um golpe a tela troca a sombra: rise -> hold (loop) -> echo -> sink -> idle. A sombra nunca sobe fora de um golpe (o sinal não mente); no K.O. e na entrada ela fica deitada. Cores: só a paleta (lilás p0/p1/p2 + ink), sem modulate; a 'transparência' é por pixel (pontilhado), então a camada é desenhada com alpha cheio."
	reg["_tempos"] = "O MESMO RELÓGIO NOS 3 ESTADOS (de pé, no chão, no clinch). Só o golpe forte tem eco (heavy / ground_punch / clinch_punch); o jab NÃO tem eco e não acende a lanterna. t = 0,0 s: mestre heavy|ground_punch|clinch_punch quadro 0 (10 fps) + sombra_rise[_ground|_clinch] quadro 0 (10 fps): a lanterna ACENDE e a sombra descola = o SINAL. t = 0,3 s: CONTATO DO GOLPE DO MESTRE (quadro 3). t = 0,4 s: a sombra está de pé: sombra_hold* em loop até 0,7 s. t = 0,5 s: o golpe do mestre termina: echo_wait[_ground|_clinch] em loop até 0,8 s. t = 0,7 s: sombra_echo* quadro 0 (10 fps). t = 0,8 s: CONTATO DO ECO (sombra_echo* quadro 1) = 0,5 s depois do golpe e 0,8 s depois do sinal (critério 15). A JANELA abre em 0,8 s: o mestre passa a window[_ground|_clinch]. t = 1,0 s: sombra_sink* (3 quadros a 10 fps). t = 1,3 s: a sombra está deitada (volta ao sombra_idle*) e a JANELA FECHA: o mestre volta ao idle / ground_bottom_idle / held_clinch. 'frame': -1 = a folha toda."
	# ---- retrato 32x32 (virado para a DIREITA) e a silhueta com UMA pista: o distintivo do quepe e o contorno lilás
	C.build(GUARDA())
	var g: Image = C.render()
	var hr2: Rect2i = C.head_rect
	var cxy := Vector2i(hr2.position.x + hr2.size.x / 2 - 16 + 1, hr2.position.y - 3)
	var por: Image = g.get_region(Rect2i(cxy, Vector2i(32, 32)))
	por.save_png(out + "assets/sprites/opponents/portrait_%s.png" % OPP)
	var sil := Image.create_empty(32, 32, false, Image.FORMAT_RGBA8)
	for y in 32:
		for x in 32:
			var c := por.get_pixel(x, y)
			if c.a == 0.0:
				continue
			var borda := false
			for o: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var xx := x + o.x
				var yy := y + o.y
				if xx < 0 or yy < 0 or xx >= 32 or yy >= 32 or por.get_pixel(xx, yy).a == 0.0:
					borda = true
			if c.to_html(false) in [L.PAL_HEX["y0"], L.PAL_HEX["y1"]]:
				sil.set_pixel(x, y, c)
			elif borda:
				sil.set_pixel(x, y, L.col("p2"))
			else:
				sil.set_pixel(x, y, L.col("d1"))
	sil.save_png(out + "assets/sprites/opponents/portrait_%s_silhouette.png" % OPP)
	reg.sprites["portrait_" + OPP] = {"file": "res://assets/sprites/opponents/portrait_%s.png" % OPP, "frame_size": [32, 32], "frames": 1, "fps": 0, "facing": "direita",
		"note": "Retrato 32x32 (recorte do próprio sprite de luta: a cabeça da guarda com o quepe, o bigode e a gola levantada), virado para a DIREITA (no HUD o adversário usa flip_h)."}
	reg.sprites["portrait_%s_silhouette" % OPP] = {"file": "res://assets/sprites/opponents/portrait_%s_silhouette.png" % OPP, "frame_size": [32, 32], "frames": 1, "fps": 0,
		"note": "Silhueta do Dossiê/cartão antes de vencer: o retrato pintado de escuro com o contorno LILÁS (a cor da sombra) e UMA pista: o distintivo de latão do quepe."}
	DirAccess.make_dir_recursive_absolute(out + "tools/art/")
	var fj := FileAccess.open(out + "tools/art/fase10e1_mestre_sprites.json", FileAccess.WRITE)
	fj.store_string(JSON.stringify(reg, "\t", false))
	fj.close()
	# ---- prancha 3x: uma fileira por faixa (mestre COM a sombra de baixo; as faixas da sombra sozinhas), pivô marcado
	var sid: Array = fr_s["sombra_idle"]
	var filas := []
	for ln in linhas:
		var frs2 := []
		var act: String = ln[0]
		var sname: String = "sombra_" + sombra_de(act)
		var sfr: Array = fr_s.get(sname, sid)
		for k in (ln[1] as Array).size():
			frs2.append(C.compor(sfr[k % sfr.size()], ln[1][k]))
		var lab := "%s_%s - %d QUADROS A %s FPS" % [OPP, act, (ln[1] as Array).size(), str(ln[4])]
		var ex: Dictionary = ln[3]
		if ex.has("hit_frame"):
			lab += " - CONTATO NO QUADRO %d" % ex.hit_frame
		if ex.has("ground_frame"):
			lab += " - CHÃO NO QUADRO %d" % ex.ground_frame
		lab += " - ALTURA " + ",".join((ln[2] as Array).map(func(a): return str(a))) + " - SOMBRA POR BAIXO: " + sname
		filas.append([lab, frs2])
	for ln in linhas_s:
		var lab := "%s_%s (CAMADA DA SOMBRA, SOZINHA) - %d QUADROS A %s FPS" % [OPP, ln[0], (ln[1] as Array).size(), str(ln[3])]
		if (ln[2] as Dictionary).has("hit_frame"):
			lab += " - CONTATO DO ECO NO QUADRO %d" % ln[2].hit_frame
		filas.append([lab, ln[1]])
	var cards := []
	var pw := 0
	var ph := 0
	for fl in filas:
		var frs: Array = fl[1]
		var u := Rect2i()
		for k in frs.size():
			var bb: Rect2i = C.bbox(frs[k])
			u = bb if k == 0 else u.merge(bb)
		u = u.grow(4).intersection(Rect2i(0, 0, W, H))
		u.size.y = mini(GY + 6, H) - u.position.y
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
	var pr := Image.create_empty(maxi(pw + 12, 900), ph + 30, false, Image.FORMAT_RGBA8)
	pr.fill(L.col("d1"))
	L.text(pr, "10E1 - O VIGIA E A SOMBRA (OPP_SEC_MESTRE): FOLHA COMPLETA EM 3X. QUADRO 220X156, PIVÔ (100,146) MARCADO EM AMARELO. VIRADO PARA A ESQUERDA.", 6, 4, "y1", 1, "ink")
	var yy := 18
	for i in filas.size():
		txt(pr, (filas[i][0] as String).to_upper(), 8, yy, "y1")
		var xx := 6
		for c3: Image in cards[i]:
			blit(pr, c3, xx, yy + 10)
			xx += c3.get_width() + 4
		yy += (cards[i][0] as Image).get_height() + 16
	pr.save_png(mock + "fase10e1_mestre_folha_x3.png")
	# ---- 1x: todos os quadros do mestre (com a sombra de baixo) em tamanho real
	var pos := []
	var ox := 6
	var fil := 0
	for fl in filas:
		for fr: Image in fl[1]:
			var bb: Rect2i = C.bbox(fr)
			if ox + bb.size.x > 634:
				ox = 6
				fil += 1
			pos.append([fr, bb, ox, fil])
			ox += bb.size.x + 4
	var alt_f := 150
	var im1 := Image.create_empty(640, 16 + (fil + 1) * alt_f, false, Image.FORMAT_RGBA8)
	im1.fill(L.col("b0"))
	L.text(im1, "10E1 - O VIGIA E A SOMBRA: TODOS OS QUADROS EM 1X (TAMANHO REAL), NA ORDEM DA FOLHA", 6, 4, "y1", 1, "ink")
	for f2 in fil + 1:
		L.R(im1, 0, 16 + (f2 + 1) * alt_f - 6, 640, 6, "d1")
	for q in pos:
		var bb: Rect2i = q[1]
		var base: int = 16 + (int(q[3]) + 1) * alt_f - 6
		blit_r(im1, q[0], bb, q[2], base - (GY + 1 - bb.position.y))
	im1.save_png(mock + "fase10e1_mestre_folha_1x.png")
	# ---- cena no hangar: 6 momentos (guarda, golpe + sombra subindo, eco, janela, chão + eco, K.O.)
	var hangar := Image.load_from_file(R + "docs/arte/mockups/fase10d_arena_b_hangar_sem_urso.png")
	hangar.convert(Image.FORMAT_RGBA8)
	var por_nome := {}
	for ln in linhas:
		por_nome[ln[0]] = ln[1]
	var cenas := [
		["GUARDA", fr_s["sombra_idle"][0], por_nome["idle"][0]],
		["GOLPE: A SOMBRA SOBE", fr_s["sombra_rise"][3], por_nome["heavy"][3]],
		["+0,5 S: O ECO", fr_s["sombra_echo"][1], por_nome["echo_wait"][0]],
		["JANELA: BATA!", fr_s["sombra_sink"][2], por_nome["window"][0]],
		["NO CHÃO: O ECO", fr_s["sombra_echo_ground"][1], por_nome["echo_wait_ground"][0]],
		["K.O.", fr_s["sombra_idle"][0], por_nome["ko"][4]],
	]
	var hz := Image.create_empty(3 * 212 - 2, 2 * 182 - 2, false, Image.FORMAT_RGBA8)
	hz.fill(L.col("d1"))
	for k in 6:
		var hg: Image = hangar.duplicate()
		var sh: Image = cenas[k][1]
		if k == 5:
			sh = quadro_sombra(S(KO_DEITADO(true), -4, 0.16))[0]
		blit(hg, sh, 360 - PIVO.x, 318 - GY)
		blit(hg, cenas[k][2], 360 - PIVO.x, 318 - GY)
		var bx := (k % 3) * 212
		var by := (k / 3) * 182
		blit_r(hz, hg, Rect2i(262, 146, 210, 180), bx, by)
		L.R(hz, bx, by, L.text_w(cenas[k][0]) + 6, 11, "ink")
		txt(hz, cenas[k][0], bx + 3, by + 2, "y1" if k == 3 else "cream")
	hz.save_png(mock + "fase10e1_mestre_folha_hangar.png")
	print("folha ok: ", dir, "  ", todas.size(), " quadros")

## qual faixa da sombra fica por baixo de cada faixa do mestre (quando nada acontece)
func sombra_de(act: String) -> String:
	match act:
		"heavy":
			return "rise"
		"echo_wait":
			return "hold"
		"window":
			return "sink"
		"ground_punch":
			return "rise_ground"
		"echo_wait_ground":
			return "hold_ground"
		"window_ground":
			return "sink_ground"
		"ground_bottom_idle", "ground_hit", "tap_out", "fall", "ground_jab":
			return "idle_ground"
		"clinch_punch":
			return "rise_clinch"
		"echo_wait_clinch":
			return "hold_clinch"
		"window_clinch":
			return "sink_clinch"
		"held_clinch", "hit_clinch", "clinch_jab":
			return "idle_clinch"
	return "idle"

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	R = args[0].replace("\\", "/").trim_suffix("/") + "/"
	var out := R
	if args.size() > 1:
		out = args[1].replace("\\", "/").trim_suffix("/") + "/"
	var mock := out + "docs/arte/mockups/"
	DirAccess.make_dir_recursive_absolute(mock)
	L = load(R + "tools/art/pixel_lib.gd").new()
	C = load(R + "tools/art/vigia10e1_lib.gd").new(L)
	var modo := "folha"
	if args.size() > 2:
		modo = args[2]
	if modo == "amostra":
		amostra(out, mock, args.size() > 1)
	else:
		folha(out, mock)
	print("ok ", mock)
	quit()
