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
	return com(sobe(GUARDA(true), V(-1, 0)), {"hN": V(144, 64), "maoN": "punho"})

func JAB() -> Dictionary:
	var P := move(GUARDA(true), V(2, 0))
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

func CHAO_ARMA() -> Dictionary:
	return com(CHAO(), {"hN": V(106, 110), "lanterna": true})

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
			"note": "Golpe rápido da mão da frente (a faca vira punho). A lanterna acende no quadro 0 (a sombra sobe junto)."}],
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
		["ground_punch", [CHAO_ARMA(), CHAO_SOCO(), CHAO()], 12.0, false, {"hit_frame": 1, "sb": ["chao_arma", "chao_soco", "chao_volta2"],
			"note": "Soco de baixo, reto para cima. A lanterna acende no quadro 0 (sombra_echo_ground começa junto); o eco do chão bate 0,5 s depois do contato."}],
		["tap_out", [CHAO_TAPA(false), CHAO_TAPA(true), CHAO_TAPA(false), CHAO_TAPA(true), CHAO_TAPA(false), CHAO_TAPA(true)], 10.0, false,
			{"sb": ["desiste"], "note": "Desiste (Finalização): de costas, bate a mão na lona três vezes (quadros 1, 3 e 5: som na lona)."}],
		["held_clinch", [PRESO(), sobe(PRESO(), V(1, 0)), sobe(PRESO(), V(0, 1)), sobe(PRESO(), V(-1, 0))], 8.0, true, {"sb": ["preso"],
			"note": "Preso no clinch: curvado para a frente, a cabeça baixa debaixo do braço do lutador, as mãos agarradas na cintura dele; se debate 1 px."}],
		["hit_clinch", [sobe(com(PRESO(), {"head": "dor"}), V(-2, 2)), sobe(com(PRESO(), {"head": "dor"}), V(-1, 1)), PRESO()], 12.0, false,
			{"sb": ["preso_dano_a", "preso_dano_b", "preso_volta"], "note": "Leva golpe preso: o corpo afunda e recua 2 px; volta ao preso."}],
		["clinch_punch", [com(PRESO(), {"lanterna": true}), PRESO_GANCHO(), PRESO()], 12.0, false, {"hit_frame": 1,
			"sb": ["preso_arma", "preso_gancho", "preso_volta3"],
			"note": "Gancho curto preso no clinch (se o Designer quiser golpe no clinch). A lanterna acende no quadro 0; sombra_echo_clinch começa junto."}],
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
	var G := GUARDA()
	var Gb := sobe(G, V(0, 1))
	return [
		["sombra_idle", [S(G, -4, 0.16), S(Gb, -4, 0.16)], 5.0, true, {},
			"Deitada no chão, atrás dele (a projeção da guarda), com a poça ligando os pés. Fica por baixo de TODAS as faixas de pé que não são golpe (idle, hit, dodge, window, entrance, land, victory)."],
		["sombra_rise", [S(G, -6, 0.30), S(G, -10, 0.55), S(G, -14, 0.80), S(G, -16, 1.0)], 10.0, false, {},
			"SOBE: começa JUNTO com o quadro 0 do heavy/jab (a lanterna acende). 4 quadros a 10 fps = 0,4 s: descola do chão, inclinada para trás, até ficar de pé em guarda. É o SINAL."],
		["sombra_hold", [S(G, -16, 1.0), S(Gb, -16, 1.0)], 5.0, true, {},
			"De pé em guarda, atrás dele, esperando a vez (loop até o sombra_echo)."],
		["sombra_echo", [S(ARMA2(), -16, 1.0), S(GOLPE(), -16, 1.0, 0.0, 1.4, ALVO_FORTE, true), S(RECUPERA(), -16, 1.0, 0.0, 1.2)], 10.0, false,
			{"hit_frame": 1}, "O ECO do direto: o mesmo golpe, com o braço esticado 1,4x (a sombra está atrás dele) até o MESMO ponto do golpe dele. Contato no quadro 1, que deve cair 0,5 s depois do contato do heavy."],
		["sombra_echo_jab", [S(ARMA_J(), -16, 1.0), S(JAB(), -16, 1.0, 0.0, 1.4, ALVO_JAB, true), S(ARMA_J(), -16, 1.0)], 12.0, false,
			{"hit_frame": 1}, "O ECO do jab: igual, mais curto."],
		["sombra_sink", [S(G, -14, 0.70, 0.05), S(G, -11, 0.45, 0.15), S(G, -7, 0.28, 0.30), S(G, -4, 0.16, 0.10)], 8.0, false, {},
			"VOLTA AO CHÃO: deita de novo, mais vazada (0,5 s). Junto com o 'window' do mestre. No último quadro volta a ser o sombra_idle."],
		["sombra_idle_ground", [S(CHAO(), -4, 0.16), S(sobe(CHAO(), V(0, 1)), -4, 0.16)], 4.0, true, {},
			"Deitada com ele no chão (projeção da guarda de chão). Por baixo de ground_bottom_idle, ground_hit e tap_out."],
		["sombra_echo_ground", [S(CHAO(), -10, 0.5), S(CHAO_ARMA(), -14, 1.0), S(CHAO_SOCO(), -14, 1.0, 0.0, 1.3, ALVO_CHAO, true),
			S(CHAO(), -10, 0.6, 0.1), S(CHAO(), -4, 0.25, 0.25)], 6.0, false, {"hit_frame": 2},
			"ECO NO CHÃO: começa junto com o quadro 0 do ground_punch. A sombra do corpo deitado se ergue atrás dele e repete o soco para cima (contato no quadro 2: 0,33 s + o tempo do eco); depois deita de novo. A 6 fps o contato cai 0,5 s depois do contato do ground_punch se a tela segurar o quadro 0 por 0,25 s (ou trocar o fps: ver _tempos)."],
		["sombra_idle_clinch", [S(PRESO(), -4, 0.16), S(sobe(PRESO(), V(0, 1)), -4, 0.16)], 4.0, true, {},
			"Deitada com ele preso no clinch. Por baixo de held_clinch e hit_clinch."],
		["sombra_echo_clinch", [S(PRESO(), -12, 0.5), S(PRESO(), -16, 1.0), S(PRESO_GANCHO(), -16, 1.0, 0.0, 1.3, ALVO_CLINCH, true),
			S(PRESO(), -12, 0.6, 0.1), S(PRESO(), -4, 0.25, 0.25)], 6.0, false, {"hit_frame": 2},
			"ECO NO CLINCH: começa junto com o quadro 0 do clinch_punch; a sombra curvada se ergue atrás dele e repete o gancho na cintura do lutador; depois deita."],
	]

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
	reg["_tempos"] = "GOLPE FORTE (critério 15, sinal >= 0,8 s antes do golpe que importa = o ECO): t = 0: heavy quadro 0 e sombra_rise quadro 0 juntos (a lanterna acende, a sombra descola). t = 0,3 s: contato do heavy (quadro 3). t = 0,4 s: sombra de pé (sombra_hold em loop; o mestre volta à guarda e passa a echo_wait quando o heavy termina). t = 0,7 s: começa o sombra_echo (3 quadros a 10 fps). t = 0,8 s: CONTATO DO ECO (sombra_echo quadro 1) = 0,5 s depois do contato do heavy e 0,8 s depois do sinal. Depois: sombra_sink (4 quadros a 8 fps, 0,5 s) junto com o 'window' do mestre: é a JANELA; ela fecha quando a sombra volta ao sombra_idle. JAB: com o jab a 12 fps o contato cai em t = 0,08 s; para o eco cair 0,5 s depois do jab e ainda ter 0,8 s de sinal, a tela pode atrasar o sombra_echo_jab para t = 0,8 s (eco 0,72 s depois do jab) ou o Designer usa o eco só no heavy: decisão do Designer. CHÃO e CLINCH: sombra_echo_ground / sombra_echo_clinch começam juntos com o quadro 0 do ground_punch / clinch_punch; a 6 fps o contato do eco cai em t = 0,33 s; para o eco cair 0,5 s depois do soco a tela segura o quadro 1 (de pé) da sombra até t = 0,58 s (o mesmo 'hold' do em pé). 'frame': -1 = a folha toda."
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
		["NO CHÃO: O ECO", fr_s["sombra_echo_ground"][2], por_nome["ground_bottom_idle"][0]],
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
		"heavy", "jab":
			return "rise"
		"echo_wait":
			return "hold"
		"window":
			return "sink"
		"ground_bottom_idle", "ground_hit", "tap_out", "fall":
			return "idle_ground"
		"ground_punch":
			return "echo_ground"
		"held_clinch", "hit_clinch":
			return "idle_clinch"
		"clinch_punch":
			return "echo_clinch"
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
