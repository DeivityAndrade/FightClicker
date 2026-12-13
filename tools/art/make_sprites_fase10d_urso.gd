extends SceneTree
## Fase 10d1 (Artista de Personagens): FOLHA COMPLETA do URSO (opp_sec_urso, ARMANDO PARDO), no acabamento da amostra v2
## aprovada pelo dono (tools/art/make_amostra_fase10d_urso_v2.gd, "gostei"). Corpo, luz, pelo e cabeças em
## tools/art/urso10d_lib.gd; aqui ficam as POSES como dados (poses-chave autorais, não interpolação) e as folhas.
##
## Como ele luta (docs/fases/fase10d1-design.md §3): de 4 (idle) -> LEVANTA no horário do ataque -> EM PÉ 1,0 s (o aviso)
## -> PATADA (desce a pata e cai de 4) -> ABERTO 1,0 s (a janela: língua de fora, cabeça baixa) -> de 4. Arranhão = de 4,
## rápido e baixo. Patada perdida (derrubado, clinch, pano) = BAIXA (de pé para 4 depressa) e arranha.
## O contrato é o das folhas de adversário (manifest night_w4_*): idle, jab (= arranhão), heavy (= patada), hit, hit_head,
## hit_body, hit_leg, dodge, tired, victory, ko, fall, ground_bottom_idle, ground_hit, ground_punch, tap_out, held_clinch,
## hit_clinch, + as do urso: stand_up, stand, open, drop, hit_stand. Retrato 32x32 e silhueta. Templo: bear_partner_idle e
## bear_partner_react (folha separada, no tamanho das pessoas das salas).
##
## Quadro 176x144, pivô (95,138) = na sola, entre as patas de trás; virado para a ESQUERDA (desenho para a direita e espelhado).
## hit_point, hands (hand_front = pata da frente de perto, hand_back = a de longe) e head_at: relativos ao pivô, já virados.
## Rodar headless de uma pasta temporária com project.godot vazio:
##   godot --headless --path <tmp> --script <repo>/tools/art/make_sprites_fase10d_urso.gd -- <repo> [<saida>]
## Grava assets/sprites/opponents/opp_sec_urso/*.png, portrait_opp_sec_urso(_silhouette).png, assets/sprites/temple/bear_partner_*.png,
## tools/art/fase10d_urso_sprites.json (registro para o manifest, NÃO mexe no manifest) e docs/arte/mockups/fase10d_urso_folha.png.

const OPP := "opp_sec_urso"
const FW := 176
const FH := 144
const PIV := Vector2i(95, 138)
const DX := 80           # x do pivô no desenho (antes de espelhar): rel_x = DX - x
const TW := 112          # quadro do templo
const TH := 96
const TPIV := Vector2i(56, 92)
const BFW := 16          # bafo (fx separado)
const BFH := 12
var bafo := []

var L
var U
var R := ""

func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)

# ================================================================================================ poses-base (da amostra v2)
func Q() -> Dictionary:
	return {
		"far_hind": [V(57, 100), V(64, 119), V(62, 132), 12, 8.5, 7, V(66, 135.4), V(9, 3.0)],
		"far_front": [V(84, 104), V(82, 121), V(83, 132), 11.5, 9.5, 8.5, V(88, 135.3), V(9.5, 3.3)],
		"torso": [[V(42, 104), V(19, 16.5), 0.0, V(-0.55, 0.85)], [V(66, 101), V(25, 17), -4.0, V(-0.85, 0.5)],
			[V(97, 103), V(16, 17), 0.0, V(-0.4, 0.9)], [V(86, 92), V(19, 19), -8.0, V(-0.9, 0.45)]],
		"neck": [V(100, 99), V(114, 107), 13.5, 11, V(-0.7, 0.75)],
		"tail": V(24, 97),
		"near_hind": [V(44, 100), V(52, 119), V(49, 132), 15, 9.5, 8, V(54, 135.3), V(11, 3.5)],
		"head": ["guarda", Vector2i(110, 94)],
		"near_front": [V(99, 101), V(103, 120), V(104, 132), 13.5, 10.5, 9.5, V(110, 135.2), V(11, 3.6)],
		"fita": [0.78, 0.86, V(97, 125)],
		"franja": [1, 0.5], "seed": 1,
		"tracos": [
			["crista", [V(70, 84), V(78, 77), V(86, 74), V(94, 75), V(102, 80)]],
			["dobra", [V(96, 86), V(92, 96), V(93, 108)]],
			["dobra", [V(52, 88), V(46, 96), V(44, 108)]],
			["mecha", [V(80, 82), V(74, 88)]], ["mecha", [V(88, 80), V(82, 87)]], ["mecha", [V(62, 86), V(56, 92)]],
			["mecha", [V(40, 90), V(34, 96)]], ["mecha", [V(103, 92), V(99, 100)]],
			["sombra", [V(60, 116), V(70, 118), V(80, 117)]],
			["dobra", [V(102, 116), V(100, 122)]]],
		"chao": [[118, 3, 5], [95, 2, 4], [63, 3, 3], [73, 2, 3]],
	}

func EP() -> Dictionary:
	return {
		"far_hind": [V(58, 100), V(70, 115), V(66, 131), 13, 8.5, 7, V(70, 135.3), V(11, 3.2)],
		"far_front": [V(74, 58), V(86, 70), V(98, 69), 11, 9, 8, V(103, 72), V(6.5, 5.5), 30.0],
		"torso": [[V(63, 96), V(17, 17), 0.0, V(-0.3, 1)], [V(69, 80), V(19, 19), -15.0, V(-0.3, 1)],
			[V(77, 63), V(19.5, 17), -20.0, V(-0.5, 0.9)], [V(71, 51), V(17, 12), -25.0, V(-0.8, 0.6)]],
		"neck": [V(80, 50), V(89, 40), 13.5, 11.5, V(-0.6, 0.8)],
		"thigh": [[V(70, 104), V(12.5, 16), -18.0, V(-0.2, 1)]],
		"near_hind": [V(68, 100), V(80, 115), V(77, 131), 12, 9, 7.5, V(82, 135.3), V(12, 3.4)],
		"head": ["urro", Vector2i(83, 19)],
		"near_front": [V(86, 56), V(100, 66), V(113, 64), 12, 9.5, 8.5, V(118, 67), V(7, 6), 35.0],
		"fita": [0.76, 0.85, V(110, 70)],
		"franja": [2, 0.5], "seed": 2,
		"tracos": [
			["crista", [V(58, 54), V(62, 46), V(68, 42), V(76, 41)]],
			["mecha", [V(66, 48), V(62, 54)]], ["mecha", [V(72, 46), V(68, 52)]],
			["dobra", [V(83, 70), V(88, 76), V(90, 84)]],
			["dobra", [V(56, 86), V(56, 96)]],
			["dobra", [V(70, 92), V(76, 98), V(80, 104)]],
			["mecha", [V(86, 60), V(84, 66)]], ["mecha", [V(80, 64), V(78, 70)]], ["mecha", [V(74, 70), V(72, 76)]],
			["mecha", [V(80, 82), V(78, 88)]], ["mecha", [V(72, 86), V(70, 92)]],
			["sombra", [V(84, 92), V(80, 98)]],
			["dobra", [V(98, 62), V(100, 68)]]],
		"garras": [[V(118, 67), 6.0, V(0.45, 1), 4, 60.0, 6.0, 35.0], [V(103, 72), 5.5, V(0.45, 1), 3, 50.0, 5.0, 35.0]],
		"chao": [[92, 3, 5], [79, 2, 3]],
	}

func PT() -> Dictionary:
	return {
		"far_hind": [V(52, 100), V(42, 116), V(33, 130), 12.5, 8.5, 7, V(35, 134.5), V(10, 3.2), 12.0],
		"far_front": [V(88, 74), V(95, 91), V(101, 104), 11, 9, 8, V(104, 108), V(6.5, 5.5), 40.0],
		"torso": [[V(57, 96), V(17, 16.5), -35.0, V(-0.8, 0.6)], [V(71, 85), V(20, 17.5), -35.0, V(-0.85, 0.5)],
			[V(87, 73), V(19, 16.5), -35.0, V(-0.8, 0.6)], [V(80, 62), V(16, 12), -38.0, V(-0.95, 0.3)]],
		"neck": [V(92, 64), V(103, 54), 13, 11, V(-0.9, 0.45)],
		"near_hind": [V(62, 100), V(78, 113), V(80, 131), 14, 9, 7.5, V(85, 135.3), V(12, 3.4)],
		"head": ["urro", Vector2i(97, 37)],
		"near_front": [V(94, 70), V(114, 73), V(128, 82), 12, 9.5, 8.5, V(133, 86), V(8, 7), 40.0],
		"fita": [0.76, 0.85, V(121, 89)],
		"franja": [3, 0.6], "seed": 3,
		"tracos": [
			["crista", [V(62, 76), V(70, 66), V(78, 58), V(86, 54), V(94, 54)]],
			["mecha", [V(70, 70), V(64, 76)]], ["mecha", [V(78, 63), V(72, 70)]], ["mecha", [V(58, 84), V(52, 90)]],
			["dobra", [V(92, 78), V(98, 86)]],
			["dobra", [V(64, 96), V(72, 104), V(76, 110)]],
			["dobra", [V(112, 60), V(114, 66)]]],
		"garras": [[V(133, 86), 7.0, V(0.8, 0.7), 4, 70.0, 6.0, 30.0], [V(104, 108), 5.5, V(0.5, 1), 3, 50.0, 4.5, 30.0]],
		"chao": [[96, 3, 5]],
		"fx": [["rastro", V(94, 70), 40.0, -95.0, 30.0], ["poeira", V(34, 136), 6, 3]],
	}

func AR() -> Dictionary:
	return {
		"far_hind": [V(57, 101), V(64, 120), V(62, 132), 12, 8.5, 7, V(66, 135.4), V(9, 3.0)],
		"far_front": [V(88, 104), V(93, 121), V(95, 132), 11.5, 9.5, 8.5, V(100, 135.3), V(9.5, 3.3)],
		"torso": [[V(42, 105), V(19, 16), 0.0, V(-0.55, 0.85)], [V(67, 101), V(26, 16), -7.0, V(-0.95, 0.3)],
			[V(98, 100), V(16, 16), -5.0, V(-0.6, 0.8)], [V(88, 91), V(19, 18), -14.0, V(-0.95, 0.3)]],
		"neck": [V(100, 94), V(114, 88), 13, 11, V(-0.9, 0.4)],
		"tail": V(24, 98),
		"near_hind": [V(44, 101), V(53, 119), V(48, 132), 15, 9.5, 8, V(53, 135.3), V(11, 3.5)],
		"head": ["rosna", Vector2i(109, 72)],
		"near_front": [V(100, 104), V(121, 114), V(139, 110), 13, 10, 9, V(144, 107), V(7, 7.5), -30.0],
		"fita": [0.76, 0.85, V(131, 117)],
		"franja": [4, 0.6], "seed": 4,
		"tracos": [
			["crista", [V(66, 86), V(76, 78), V(86, 73), V(96, 75)]],
			["mecha", [V(78, 80), V(70, 84)]], ["mecha", [V(60, 88), V(52, 92)]], ["mecha", [V(90, 78), V(82, 82)]],
			["dobra", [V(98, 86), V(96, 96)]],
			["dobra", [V(52, 89), V(46, 97), V(44, 108)]],
			["sombra", [V(60, 115), V(72, 117), V(84, 116)]],
			["dobra", [V(119, 106), V(121, 112)]]],
		"garras": [[V(144, 107), 7.0, V(1, -0.45), 4, 80.0, 6.0, 30.0]],
		"chao": [[106, 3, 5], [63, 3, 3]],
		"fx": [["garras", V(128, 110), 20.0, 50.0, -18.0, 4], ["vel", [[V(20, 92), 10], [V(16, 104), 8], [V(22, 116), 9], [V(40, 82), 6]]],
			["poeira", V(54, 137), 5, 9]],
	}

## Deitado de lado (K.O.): o corpo no chão, a corcunda em cima, as pernas de perto esticadas para a frente e para trás.
func DEITADO() -> Dictionary:
	return {
		"far_hind": [V(56, 124), V(66, 128), V(76, 131), 9, 7, 6, V(80, 133.5), V(7, 3.0), 0.0],
		"far_front": [V(92, 124), V(104, 128), V(114, 131), 9, 7.5, 6.5, V(118, 133.5), V(7, 3.0), 0.0],
		"torso": [[V(44, 125), V(18, 12.5), 0.0, V(-0.9, 0.4)], [V(68, 124), V(25, 13.5), 0.0, V(-1, 0.2)],
			[V(92, 125), V(15, 12), 0.0, V(-0.8, 0.5)], [V(82, 115), V(17, 8), 4.0, V(-1, 0.1)]],
		"neck": [V(98, 124), V(110, 126), 11.5, 10, V(-1, 0.3)],
		"tail": V(25, 119),
		"near_hind": [V(46, 126), V(32, 131), V(20, 134), 12, 8.5, 7, V(16, 135.2), V(8, 3.2), 0.0],
		"head": ["ko", Vector2i(104, 113)],
		"near_front": [V(96, 128), V(110, 132), V(124, 134), 11, 8.5, 7.5, V(129, 135.4), V(8, 3.0), 0.0],
		"head_front": true,
		"fita": [0.78, 0.88, V(118, 131)],
		"franja": [6, 0.4], "seed": 6,
		"tracos": [["crista", [V(54, 110), V(66, 108), V(80, 107), V(92, 110)]], ["mecha", [V(70, 112), V(64, 116)]],
			["mecha", [V(48, 116), V(42, 120)]]],
		"garras": [[V(129, 135), 5.0, V(1, 0.2), 3, 40.0, 3.0, 20.0], [V(16, 135), 5.0, V(-1, 0.1), 3, 40.0, 3.0, -20.0]],
	}

## De costas no chão (Por cima / Finalização): a barriga para cima, as 4 patas no ar, a cabeça deitada na lona.
func COSTAS() -> Dictionary:
	return {
		"far_hind": [V(58, 120), V(66, 106), V(64, 96), 10, 8, 7, V(66, 92), V(6.5, 4.5), 80.0],
		"far_front": [V(88, 120), V(96, 108), V(98, 98), 9.5, 8, 7, V(100, 94), V(6, 4.5), 80.0],
		"torso": [[V(44, 125), V(18, 12.5), 0.0, V(-0.9, -0.4)], [V(68, 124), V(25, 13), 0.0, V(-1, -0.2)],
			[V(92, 124), V(15, 12.5), 0.0, V(-0.8, -0.4)]],
		"neck": [V(98, 125), V(110, 127), 11.5, 10, V(-1, 0.3)],
		"near_hind": [V(48, 119), V(56, 104), V(52, 94), 12, 9, 7.5, V(54, 90), V(7, 5), 75.0],
		"head": ["rosna", Vector2i(104, 112)],
		"near_front": [V(94, 118), V(106, 106), V(110, 96), 11, 8.5, 7.5, V(112, 92), V(6.5, 5), 80.0],
		"head_front": true,
		"fita": [0.76, 0.85, V(102, 99)],
		"franja": [7, 0.4], "seed": 7,
		"tracos": [["mecha", [V(60, 114), V(66, 112)]], ["mecha", [V(80, 114), V(86, 113)]], ["dobra", [V(76, 130), V(88, 131)]]],
		"garras": [[V(112, 88), 4.5, V(0.3, -1), 3, 50.0, 4.0, 30.0], [V(54, 86), 4.5, V(0.3, -1), 3, 50.0, 4.0, 30.0]],
	}

# ================================================================================================ utilidades de pose
func dup(P: Dictionary) -> Dictionary:
	return P.duplicate(true)

func _org(P: Dictionary, k: String, d: Vector2) -> void:
	if not P.has("org"):
		P["org"] = {}
	P.org[k] = (P.org.get(k, Vector2.ZERO) as Vector2) + d

## desloca o tronco (massas, pescoço, rabo, mechas) e opcionalmente a raiz dos membros
func mv_torso(P: Dictionary, d: Vector2, raizes := true) -> void:
	for t in P.torso:
		t[0] = (t[0] as Vector2) + d
	if P.has("neck"):
		P.neck[0] = (P.neck[0] as Vector2) + d
		P.neck[1] = (P.neck[1] as Vector2) + d
	if P.has("tail"):
		P.tail = (P.tail as Vector2) + d
	for t in P.get("thigh", []):
		t[0] = (t[0] as Vector2) + d
	for tr in P.get("tracos", []):
		var pts: Array = tr[1]
		for j in pts.size():
			pts[j] = (pts[j] as Vector2) + d
	_org(P, "torso", d)
	if raizes:
		for k in ["far_hind", "far_front", "near_hind", "near_front"]:
			if P.has(k):
				P[k][0] = (P[k][0] as Vector2) + d
				P[k][1] = (P[k][1] as Vector2) + d * 0.5

func mv_head(P: Dictionary, d: Vector2i) -> void:
	P.head[1] = (P.head[1] as Vector2i) + d
	if P.has("neck"):
		P.neck[1] = (P.neck[1] as Vector2) + Vector2(d)
	_org(P, "head", Vector2(d))

## move a pata inteira de um membro (junta pela metade), com garras e fita
func mv_paw(P: Dictionary, k: String, d: Vector2) -> void:
	P[k][2] = (P[k][2] as Vector2) + d
	P[k][1] = (P[k][1] as Vector2) + d * 0.5
	P[k][6] = (P[k][6] as Vector2) + d
	for g in P.get("garras", []):
		if (g[0] as Vector2).distance_to((P[k][6] as Vector2) - d) < 3.0:
			g[0] = (g[0] as Vector2) + d
	if k == "near_front" and P.has("fita"):
		P.fita[2] = (P.fita[2] as Vector2) + d

func mv_all(P: Dictionary, d: Vector2) -> void:
	mv_torso(P, d, false)
	mv_head(P, Vector2i(d))
	for k in ["far_hind", "far_front", "near_hind", "near_front"]:
		if P.has(k):
			for j in [0, 1, 2, 6]:
				P[k][j] = (P[k][j] as Vector2) + d
	for g in P.get("garras", []):
		g[0] = (g[0] as Vector2) + d
	if P.has("fita"):
		P.fita[2] = (P.fita[2] as Vector2) + d
	for c in P.get("chao", []):
		c[0] = float(c[0]) + d.x
	for kk in ["far", "near_front", "near_hind"]:
		_org(P, kk, d)

func set_limb(P: Dictionary, k: String, a: Vector2, b: Vector2, c: Vector2, paw: Vector2, rot := 0.0, paw_r = null) -> void:
	P[k][0] = a
	P[k][1] = b
	P[k][2] = c
	P[k][6] = paw
	if paw_r != null:
		P[k][7] = paw_r
	if P[k].size() <= 8:
		P[k].append(rot)
	else:
		P[k][8] = rot

## respiração de 4 patas: o tronco sobe b px (as patas ficam no chão) e o peso vai w px para a frente
func respira(P: Dictionary, b: float, w: float) -> Dictionary:
	var R2 := dup(P)
	mv_torso(R2, V(w * 0.5, -b))
	mv_head(R2, Vector2i(int(w), int(-b)))
	return R2

# ================================================================================================ as animações
var anims := []   # [nome, quadros(Array de P), fps, extra Dictionary]

## Chão das garras recalculado para as patas plantadas (quando a pata anda).
func chao_de(P: Dictionary, no_ar: Array) -> Array:
	var c := []
	for k in ["near_front", "far_front", "near_hind", "far_hind"]:
		if P.has(k) and not k in no_ar:
			var pc: Vector2 = P[k][6]
			var pr: Vector2 = P[k][7]
			c.append([pc.x + pr.x - 3.0, 3 if k.begins_with("near") else 2, 5 if k == "near_front" else 3])
	return c

## de 4 andando: o pé vai d px para a frente e sobe "ar" px na passagem
func passo(q: Dictionary, d: Dictionary, ar: Array, sobe: float) -> Dictionary:
	var P := dup(q)
	for k in d:
		mv_paw(P, k, V(d[k], 0))
	for k in ar:
		mv_paw(P, k, V(0, -3))
	mv_torso(P, V(0, -sobe), false)
	mv_head(P, Vector2i(0, int(-sobe)))
	P.chao = chao_de(P, ar)
	P.garras = []
	return P

## SENTADO (escala da luta): nas ancas, larga e baixa, as patas da frente apoiadas nos joelhos. drop = desce sobre os destroços.
func SENTA(drop: float, cab := "guarda") -> Dictionary:
	var d := V(0, drop)
	return {
		"far_hind": [V(52, 116) + d, V(72, 112) + d, V(80, 130), 13, 9, 7.5, V(86, 135.2), V(10, 3.3), 0.0],
		"far_front": [V(70, 82) + d, V(76, 98) + d, V(80, 108) + d, 11, 9, 8, V(84, 111) + d, V(7, 5), 35.0],
		"torso": [[V(56, 112) + d, V(21, 17), 0.0, V(-0.3, 1)], [V(64, 96) + d, V(19, 18), -10.0, V(-0.3, 1)],
			[V(68, 80) + d, V(17, 15), -15.0, V(-0.5, 0.85)], [V(62, 70) + d, V(15, 10), -25.0, V(-0.85, 0.5)]],
		"neck": [V(70, 70) + d, V(80, 62) + d, 13, 11, V(-0.6, 0.8)],
		"tail": V(35, 122) + d,
		"thigh": [[V(64, 116) + d, V(15, 11), 8.0, V(0.7, 0.7)]],
		"near_hind": [V(60, 118) + d, V(82, 116) + d, V(90, 131), 14, 9.5, 8, V(96, 135.3), V(11, 3.4), 0.0],
		"head": [cab, Vector2i(76, 44 + int(drop))],
		"near_front": [V(78, 80) + d, V(86, 96) + d, V(90, 108) + d, 12, 9.5, 8.5, V(94, 111) + d, V(7.5, 5.5), 35.0],
		"fita": [0.76, 0.85, V(86, 112) + d],
		"franja": [9, 0.5], "seed": 9,
		"tracos": [["crista", [V(52, 76) + d, V(58, 68) + d, V(66, 64) + d]], ["mecha", [V(62, 74) + d, V(58, 80) + d]],
			["dobra", [V(74, 88) + d, V(78, 96) + d]], ["dobra", [V(46, 100) + d, V(44, 112) + d]], ["mecha", [V(68, 92) + d, V(66, 98) + d]],
			["sombra", [V(66, 124) + d, V(80, 125) + d]]],
		"garras": [[V(94, 111) + d, 6.0, V(0.5, 1), 4, 60.0, 4.5, 30.0], [V(84, 111) + d, 5.0, V(0.5, 1), 3, 50.0, 4.0, 30.0]],
		"chao": [[104, 3, 4], [93, 2, 3]],
	}

## PRESO no clinch: de 4, a cabeça baixa e para a frente (debaixo do braço do lutador), o lombo empurrado para baixo.
func PRESO(dy := 0.0) -> Dictionary:
	var P := dup(Q())
	P.head = ["rosna", Vector2i(116, 106 + int(dy))]
	mv_torso(P, V(2, 4 + dy))
	P.neck = [V(102, 104 + dy), V(120, 116 + dy), 13.0, 10.5, V(-0.6, 0.8)]
	set_limb(P, "near_front", V(101, 106 + dy), V(110, 122), V(112, 132), V(118, 135.2), 0.0, V(11, 3.6))
	set_limb(P, "far_front", V(86, 108 + dy), V(92, 122), V(94, 132), V(99, 135.3), 0.0, V(9.5, 3.3))
	P.chao = [[126, 3, 5], [104, 2, 4], [63, 3, 3], [73, 2, 3]]
	P.tracos.append(["sombra", [V(100, 98 + dy), V(110, 102 + dy)]])
	return P

func montar() -> void:
	var q := Q()
	# ---- de4: 3 quadros a 3 fps, o lombo sobe e a cabeça balança 1 px
	var q1 := respira(q, 1, 0)
	var q2 := respira(q, 1, 1)
	anims.append(["idle", [q, q1, q2], 3.0, {"loop": true, "sb": ["de4"],
		"_ideia": "de4 (a guarda): respira com o lombo, a cabeça balança 1 px; as patas plantadas. Corpo largo e baixo (66 px)."}])
	# ---- anda_de4: 4 quadros a 8 fps (entrada e derrota)
	var w0 := passo(q, {"near_front": 6.0, "far_front": -4.0, "near_hind": -5.0, "far_hind": 5.0}, [], 0)
	var w1 := passo(q, {"near_front": 1.0, "far_front": 1.0, "near_hind": 0.0, "far_hind": 0.0}, ["far_front", "near_hind"], 1)
	var w2 := passo(q, {"near_front": -4.0, "far_front": 6.0, "near_hind": 5.0, "far_hind": -5.0}, [], 0)
	var w3 := passo(q, {"near_front": 1.0, "far_front": 1.0, "near_hind": 0.0, "far_hind": 0.0}, ["near_front", "far_hind"], 1)
	anims.append(["walk", [w0, w1, w2, w3], 8.0, {"loop": true, "sb": ["anda_de4"],
		"_ideia": "anda_de4: passo de urso (lateral: as duas patas do mesmo lado quase juntas), o lombo sobe 1 px na passagem. Anda para a esquerda; quem move o sprite é a tela."}])
	# ---- levanta (S1) e em_pe (S2): a altura da cabeça em pé é FIXA em todos os quadros em_pe/arma
	var l1 := {
		"far_hind": [V(52, 100), V(62, 117), V(58, 132), 12, 8.5, 7, V(62, 135.4), V(10, 3.0)],
		"far_front": [V(88, 92), V(96, 106), V(100, 116), 11, 9, 8, V(104, 120), V(6.5, 5.5), 40.0],
		"torso": [[V(52, 104), V(18, 16.5), -15.0, V(-0.55, 0.85)], [V(70, 94), V(22, 17), -25.0, V(-0.8, 0.6)],
			[V(90, 84), V(17, 17), -30.0, V(-0.5, 0.85)], [V(82, 76), V(18, 16), -35.0, V(-0.9, 0.45)]],
		"neck": [V(96, 80), V(108, 78), 13.5, 11, V(-0.8, 0.6)],
		"near_hind": [V(58, 100), V(70, 116), V(66, 132), 14, 9, 7.5, V(71, 135.3), V(12, 3.4)],
		"head": ["urro", Vector2i(101, 60)],
		"near_front": [V(98, 90), V(108, 104), V(114, 114), 12.5, 10, 9, V(118, 118), V(7, 6), 40.0],
		"fita": [0.76, 0.85, V(110, 116)],
		"franja": [5, 0.5], "seed": 5,
		"tracos": [["crista", [V(64, 90), V(72, 82), V(80, 76), V(90, 72)]], ["mecha", [V(72, 86), V(66, 92)]],
			["dobra", [V(92, 92), V(96, 102)]], ["dobra", [V(58, 92), V(56, 104)]]],
		"garras": [[V(118, 118), 6.0, V(0.5, 1), 4, 60.0, 5.0, 30.0], [V(104, 120), 5.5, V(0.5, 1), 3, 50.0, 4.0, 30.0]],
		"chao": [[84, 3, 4], [70, 2, 3]],
		"fx": [["poeira", V(112, 136), 4, 5]],
	}
	anims.append(["stand_up", [l1], 6.0, {"sb": ["levanta"],
		"_ideia": "levanta (S1, 0,15 s): meio corpo, as patas da frente saindo do chão, já urrando. Depois 'stand'."}])
	var ep := EP()
	var ep1 := dup(ep)
	mv_torso(ep1, V(-1, -1))
	mv_paw(ep1, "near_front", V(0, 1))
	mv_paw(ep1, "far_front", V(0, 1))
	anims.append(["stand", [ep, ep1], 4.0, {"loop": true, "sb": ["em_pe"],
		"_ideia": "em_pe (S2, 118 px): de pé, boca aberta, patas da frente meio abertas; o peito enche e esvazia (a cabeça NÃO muda de altura: o EM PÉ! tem y fixo)."}])
	# ---- arma (S4): a pata da frente vai para trás e para cima; a cabeça na mesma altura
	var p0 := dup(ep)
	set_limb(p0, "near_front", V(84, 54), V(80, 38), V(86, 24), V(89, 19), -30.0, V(7, 6))
	p0.garras = [[V(89, 19), 6.5, V(0.3, -1), 4, 70.0, 6.0, 30.0], [V(103, 72), 5.5, V(0.45, 1), 3, 50.0, 5.0, 35.0]]
	p0.fita = [0.76, 0.85, V(82, 30)]
	mv_torso(p0, V(-2, 0))
	anims.append(["arm", [p0], 6.0, {"sb": ["arma"],
		"_ideia": "arma (S4, 0,15 s antes da patada): a pata de perto vai para trás e para cima, o corpo pende para trás. A cabeça na altura do em_pe."}])
	# ---- patada_a (contato, = v2) e patada_b (o peso continua), desce (D1)
	var p2 := PT()
	var p3 := {
		"far_hind": [V(52, 100), V(46, 117), V(40, 131), 12.5, 8.5, 7, V(42, 135), V(10, 3.2), 10.0],
		"far_front": [V(88, 96), V(96, 112), V(100, 126), 11, 9, 8, V(104, 130), V(7, 5), 30.0],
		"torso": [[V(56, 99), V(17, 16.5), -20.0, V(-0.7, 0.7)], [V(72, 93), V(22, 17), -18.0, V(-0.85, 0.5)],
			[V(92, 94), V(17, 17), -10.0, V(-0.6, 0.8)], [V(84, 82), V(18, 16), -18.0, V(-0.95, 0.3)]],
		"neck": [V(98, 90), V(110, 92), 13, 11, V(-0.8, 0.6)],
		"near_hind": [V(62, 100), V(76, 115), V(78, 132), 14, 9, 7.5, V(83, 135.3), V(12, 3.4)],
		"head": ["urro", Vector2i(105, 77)],
		"near_front": [V(98, 94), V(116, 108), V(128, 122), 12.5, 10, 9, V(133, 126), V(8, 6), 30.0],
		"fita": [0.76, 0.85, V(122, 124)],
		"franja": [3, 0.6], "seed": 3,
		"tracos": [["crista", [V(62, 86), V(72, 78), V(82, 72), V(92, 74)]], ["mecha", [V(72, 82), V(66, 88)]],
			["dobra", [V(96, 86), V(96, 98)]], ["dobra", [V(62, 92), V(60, 104)]]],
		"garras": [[V(133, 126), 7.0, V(0.8, 0.6), 4, 60.0, 5.0, 25.0], [V(104, 130), 5.0, V(0.6, 1), 3, 40.0, 4.0, 20.0]],
		"chao": [[95, 3, 5]],
		"fx": [["vel", [[V(30, 70), 8], [V(36, 80), 6]]]],
	}
	var desce := dup(q)
	desce.head = ["urro", Vector2i(110, 92)]
	mv_torso(desce, V(0, 2))
	desce.fx = [["poeira", V(112, 136), 6, 31], ["poeira", V(86, 136), 5, 32]]
	anims.append(["heavy", [p0, p2, p3, desce], 10.0, {"hit_frame": 1, "hit_point": [DX - 133, 86 - 138], "sb": ["arma", "patada_a", "patada_b", "desce"],
		"_ideia": "PATADA: arma (0), patada_a = CONTATO no alto (1, a v2, 100 px, com o arco), patada_b o peso continua (2), desce: as patas batem no chão com poeira (3). Depois 'open' por 1,0 s. O 'stand' + 'arm' antes somam o stand_s de 1,0 s."}])
	# ---- aberto (D2): A pose que mais importa depois do em pé. Cabeça ABAIXO do ombro, boca aberta, língua de fora
	var aberto := dup(q)
	aberto.head = ["ofega", Vector2i(113, 110)]
	mv_torso(aberto, V(0, 2))
	aberto.neck = [V(100, 101), V(118, 120), 13.0, 10.5, V(-0.5, 0.9)]
	set_limb(aberto, "near_front", V(99, 103), V(104, 121), V(105, 132), V(111, 135.2), 0.0, V(11, 3.6))
	aberto.tracos.append(["sombra", [V(98, 96), V(106, 104)]])
	aberto.tracos.append(["crista", [V(70, 84), V(80, 79), V(90, 79)]])
	var ab1 := dup(aberto)
	mv_torso(ab1, V(0, 1))
	mv_head(ab1, Vector2i(0, 1))
	anims.append(["open", [aberto, ab1], 4.0, {"loop": true, "sb": ["aberto"],
		"_ideia": "ABERTO (D2, a janela de 1,0 s): de 4, a cabeça ABAIXO da linha do ombro (a única pose de 4 assim), pálpebra caída, boca aberta, língua de fora; ofega. O bafo é o fx_urso_breath, na boca (breath_at)."}])
	var fecha := dup(q)
	fecha.head = ["guarda", Vector2i(111, 99)]
	mv_torso(fecha, V(0, 2))
	anims.append(["close", [fecha], 10.0, {"sb": ["fecha"],
		"_ideia": "fecha (D4, 0,1 s): a cabeça sobe de volta para a guarda; depois 'idle'."}])
	anims.append(["tired", [aberto, ab1], 4.0, {"loop": true, "sb": [],
		"_ideia": "Cansado / vitória do jogador por pontos: o mesmo corpo do 'open' (de 4, ofegando)."}])
	# ---- arranha_a (antecipação) e arranha_b (contato, = v2)
	var a0 := dup(q)
	a0.head = ["rosna", Vector2i(111, 95)]
	mv_torso(a0, V(2, 2))
	set_limb(a0, "near_front", V(101, 103), V(99, 117), V(104, 124), V(109, 126), -10.0, V(7, 6))
	a0.garras = [[V(109, 126), 6.0, V(1, 0.2), 4, 60.0, 5.0, 25.0]]
	a0.fita = [0.76, 0.85, V(100, 123)]
	a0.chao = [[95, 2, 4], [63, 3, 3], [73, 2, 3]]
	var a2 := AR()
	anims.append(["jab", [a0, a2, q], 12.0, {"hit_frame": 1, "hit_point": [DX - 146, 105 - 138], "sb": ["arranha_a", "arranha_b"],
		"_ideia": "ARRANHÃO: arranha_a (0): a cabeça baixa e o ombro avança, a pata recolhe; arranha_b (1) = CONTATO, a pata varre baixo com os 3 riscos e as linhas de velocidade (a v2, 66 px); volta ao de4 (2). Sempre de 4."}])
	# ---- dano
	var h0 := dup(q)
	h0.head = ["rosna", Vector2i(106, 89)]
	mv_torso(h0, V(-3, -1))
	h0.tracos.append(["crista", [V(82, 72), V(90, 70)]])
	anims.append(["hit", [h0, h0, q], 12.0, {"sb": ["dano_de4"],
		"_ideia": "dano_de4: a cabeça recua e sobe, o ombro arrepia, o corpo recua sem tirar as patas; volta. (Na janela aberta, segurar o quadro 0 um quadro a mais.)"}])
	var hs0 := dup(ep)
	hs0.head = ["rosna", Vector2i(81, 19)]
	mv_torso(hs0, V(-3, 0))
	mv_paw(hs0, "near_front", V(-4, -2))
	anims.append(["hit_stand", [hs0, ep], 8.0, {"sb": ["dano_em_pe"],
		"_ideia": "dano_em_pe: leva o golpe DE PÉ, balança para trás e CONTINUA DE PÉ (acertar não cancela a patada). A cabeça na mesma altura."}])
	# ---- esquiva (nunca em pé)
	var d1 := dup(q)
	mv_all(d1, V(-7, 0))
	mv_head(d1, Vector2i(-4, 3))
	var d0 := dup(q)
	mv_all(d0, V(-3, 0))
	mv_head(d0, Vector2i(-2, 1))
	anims.append(["dodge", [d1, d0, q], 10.0, {"sb": ["esquiva_de4"],
		"_ideia": "esquiva_de4 (0): o corpo inteiro recua de 4 e a cabeça baixa; volta. Nunca levanta para esquivar."}])
	# ---- chão (de costas) e chao_arranha
	var g0 := COSTAS()
	var g1 := COSTAS()
	mv_paw(g1, "near_front", V(1, -2))
	mv_paw(g1, "far_hind", V(-1, -2))
	mv_paw(g1, "near_hind", V(1, 1))
	anims.append(["ground_bottom_idle", [g0, g1], 4.0, {"loop": true, "sb": ["chao"],
		"_ideia": "chao: de costas, as 4 patas no ar, a cabeça na lona rosnando; as patas mexem devagar. Nunca em pé."}])
	var f_cai := dup(h0)
	var f_meio := COSTAS()
	mv_all(f_meio, V(0, -5))
	for k in ["near_front", "far_front", "near_hind", "far_hind"]:
		mv_paw(f_meio, k, V(6, 12))
	f_meio.fx = [["poeira", V(64, 136), 6, 21]]
	anims.append(["fall", [f_cai, f_meio, g0], 10.0, {"ground_frame": 1, "sb": ["chao"],
		"_ideia": "Derrubado (Por cima / Finalização): o tranco (0), rola de costas e bate com poeira (1), de costas (2 = chao)."}])
	var em_pe_cai := dup(ep)
	mv_torso(em_pe_cai, V(-6, 8))
	em_pe_cai.head = ["rosna", Vector2i(74, 30)]
	anims.append(["fall_stand", [em_pe_cai, f_meio, g0], 10.0, {"ground_frame": 1, "sb": ["chao"],
		"_ideia": "Derrubado NO MEIO DO AVISO (em pé -> chao): tomba para trás (0), bate de costas (1), chao (2). As patas que armavam caem junto."}])
	var gh0 := COSTAS()
	mv_head(gh0, Vector2i(-2, 2))
	mv_torso(gh0, V(0, 1), false)
	for k in ["near_front", "far_front"]:
		mv_paw(gh0, k, V(-3, 3))
	anims.append(["ground_hit", [gh0, gh0, g0], 12.0, {"sb": [],
		"_ideia": "Leva golpe no chão: a cabeça bate na lona, as patas da frente encolhem; volta."}])
	var gp1 := COSTAS()
	set_limb(gp1, "near_front", V(94, 118), V(108, 106), V(122, 98), V(127, 95), 30.0, V(6.5, 5))
	gp1.garras = [[V(128, 92), 6.0, V(0.7, -1), 4, 60.0, 5.0, 25.0]]
	gp1.fita = [0.76, 0.85, V(116, 101)]
	gp1.fx = [["garras", V(116, 112), 16.0, -20.0, -75.0, 3]]
	anims.append(["ground_punch", [g1, gp1, g0], 12.0, {"hit_frame": 1, "hit_point": [DX - 130, 94 - 138], "sb": ["chao_arranha"],
		"_ideia": "chao_arranha: de costas, varre a pata de perto para cima com os riscos de garra para cima (1 = contato); volta."}])
	var t_up := COSTAS()
	set_limb(t_up, "near_front", V(94, 118), V(108, 110), V(118, 112), V(122, 110), 0.0, V(6.5, 5))
	t_up.garras = [[V(122, 108), 4.5, V(0.6, -1), 3, 50.0, 4.0, 30.0]]
	var t_dn := COSTAS()
	set_limb(t_dn, "near_front", V(94, 118), V(110, 124), V(122, 132), V(127, 134.5), 0.0, V(8, 3.2))
	t_dn.garras = [[V(133, 135), 4.0, V(1, 0.3), 3, 40.0, 3.0, 20.0]]
	t_dn.fita = [0.78, 0.88, V(118, 128)]
	anims.append(["tap_out", [t_up, t_dn, t_up, t_dn, t_up, t_dn], 10.0, {"sb": [],
		"_ideia": "Desiste (Finalização): de costas, bate a pata na lona três vezes."}])
	# ---- preso no clinch (de 4, cabeça presa), preso_arranha
	var c0 := PRESO()
	var c1 := PRESO(1.0)
	mv_paw(c1, "near_front", V(1, 0))
	var c2 := PRESO(-1.0)
	mv_torso(c2, V(-1, 0))
	anims.append(["held_clinch", [c0, c1, c0, c2, c1, c0], 8.0, {"loop": true, "sb": ["preso"],
		"_ideia": "preso: de 4, a cabeça baixa e para a frente (presa debaixo do braço do lutador), o lombo empurrado para baixo; se debate 1 px. Nunca em pé."}])
	var ch0 := PRESO(2.0)
	mv_torso(ch0, V(-2, 0))
	anims.append(["hit_clinch", [ch0, ch0, c0], 12.0, {"sb": [],
		"_ideia": "Leva golpe preso: o corpo afunda e recua 2 px; volta ao preso."}])
	var cs := PRESO()
	set_limb(cs, "near_front", V(101, 106), V(116, 122), V(130, 128), V(135, 129), -10.0, V(7, 5))
	cs.garras = [[V(135, 129), 6.0, V(1, 0.1), 4, 60.0, 5.0, 25.0]]
	cs.fita = [0.76, 0.85, V(124, 130)]
	cs.fx = [["garras", V(122, 118), 14.0, 70.0, 20.0, 3]]
	anims.append(["clinch_scratch", [c0, cs, c0], 12.0, {"hit_frame": 1, "hit_point": [DX - 138, 126 - 138], "sb": ["preso_arranha"],
		"_ideia": "preso_arranha: preso, uma pata varre a perna do lutador (1 = contato, baixo); volta."}])
	# ---- K.O.: de 4 tomba de lado; em pé cai para trás, alto e lento
	var k_a := dup(q)
	k_a.head = ["ko", Vector2i(110, 104)]
	mv_torso(k_a, V(0, 6))
	k_a.neck[1] = V(114, 114)
	set_limb(k_a, "near_front", V(99, 108), V(106, 122), V(112, 129), V(116, 134.5), 0.0, V(10, 3.4))
	set_limb(k_a, "far_front", V(84, 110), V(86, 124), V(90, 131), V(94, 135), 0.0, V(9, 3.0))
	k_a.garras = []
	k_a.chao = [[124, 3, 4], [63, 3, 3]]
	var k_b := DEITADO()
	mv_all(k_b, V(2, -6))
	var k_c := DEITADO()
	k_c.fx = [["poeira", V(60, 136), 7, 13], ["poeira", V(110, 136), 5, 14]]
	anims.append(["ko", [h0, k_a, k_b, k_c, DEITADO()], 8.0, {"hold_last": true, "ground_frame": 3, "sb": ["ko_cai", "ko_chao"],
		"_ideia": "K.O. de 4: o golpe (0), as patas da frente cedem (1), tomba de lado (2), bate com poeira (3), ko_chao deitado de olho fechado e língua de fora (4)."}])
	var ks_a := dup(ep)
	ks_a.head = ["ko", Vector2i(74, 22)]
	mv_torso(ks_a, V(-5, 3))
	mv_paw(ks_a, "near_front", V(-8, -14))
	mv_paw(ks_a, "far_front", V(-10, -12))
	var ks_b := COSTAS()
	mv_all(ks_b, V(-6, -10))
	ks_b.head = ["ko", Vector2i(98, 102)]
	anims.append(["ko_stand", [hs0, ks_a, ks_b, k_c, DEITADO()], 6.0, {"hold_last": true, "ground_frame": 3, "sb": ["ko_cai"],
		"_ideia": "K.O. EM PÉ (no meio do aviso): balança (0), cai para trás alto e lento com as patas para o alto (1-2), bate (3), ko_chao (4). A patada não sai."}])
	# ---- vitória (derrota do jogador): em pé urrando
	var v1 := dup(ep)
	set_limb(v1, "far_front", V(72, 52), V(66, 36), V(64, 24), V(64, 19), -40.0, V(6.5, 5.5))
	v1.garras = [[V(118, 67), 6.0, V(0.45, 1), 4, 60.0, 6.0, 35.0], [V(64, 19), 5.5, V(0.1, -1), 3, 50.0, 5.0, 30.0]]
	anims.append(["victory", [ep, v1, ep, ep1], 4.0, {"loop": true, "sb": [],
		"_ideia": "Ele vence: em pé urrando, ergue uma pata. (A derrota do storyboard §5 usa o walk de volta ao banco e o bench_wreck.)"}])
	# ---- entrada: sentado no banco, nos destroços (piscada), levanta dos destroços para 4
	anims.append(["bench_sit", [SENTA(-6)], 1.0, {"sb": ["sentado_banco"],
		"_ideia": "sentado_banco (E2): nas ancas sobre o banco (o banco é do Diretor de Arte), largo e baixo, as patas da frente nos joelhos. O traseiro fica em y=123 do quadro (15 px acima do chão): o assento do banco do Diretor de Arte vai aí."}])
	anims.append(["bench_wreck", [SENTA(0), SENTA(0), SENTA(0, "pisca"), SENTA(0)], 4.0, {"loop": true, "sb": ["sentado_destrocos"],
		"_ideia": "sentado_destrocos (E3-E4): o MESMO sentado 6 px mais baixo (o banco quebrou), sem expressão; 1 piscada (quadro 2)."}])
	anims.append(["bench_rise", [l1, q], 10.0, {"sb": ["levanta_dos_destrocos"],
		"_ideia": "levanta_dos_destrocos (no LUTEM!, 0,2 s): sai dos destroços inclinando para a frente (0) e cai em de4 (1)."}])

# ================================================================================================ templo
## O urso do templo (só enfeite, design §7, storyboard §6.2): SENTADO nas ancas, EMPURRA um tronco velho em pé (o tronco tomba para
## longe e volta). No tamanho das pessoas das salas (~66 px; o Osmar tem ~60). Reação ao crítico: vira a cabeça para o saco e volta.
func SENTADO(push: float, olha := false) -> Dictionary:
	var px := push
	var tilt := push * 1.6
	var lb := V(104, 132)                       # base do tronco (fica no chão)
	var ang := deg_to_rad(tilt)
	var lc := lb + Vector2(sin(ang), -cos(ang)) * 15.0
	var P := {
		"far_hind": [V(70, 124), V(86, 128), V(96, 131), 9, 7, 6, V(100, 133), V(4, 6.5), -60.0],
		"far_front": [V(70, 92), V(82, 96), V(90 + px, 94 - px * 0.3), 8, 6.5, 6, V(93 + px, 94 - px * 0.3), V(4.5, 5), 0.0],
		"torso": [[V(66, 122), V(17, 14), 0.0, V(-0.5, 0.85)], [V(68 + px * 0.2, 106), V(15, 15), -8.0 - px, V(-0.3, 1)],
			[V(72 + px * 0.4, 92), V(14, 13), -12.0 - px, V(-0.5, 0.85)], [V(66 + px * 0.3, 83), V(12, 9), -18.0, V(-0.85, 0.5)]],
		"neck": [V(73 + px * 0.4, 82), V(78 + px * 0.5, 75), 10, 8.5, V(-0.6, 0.8)],
		"thigh": [[V(72, 124), V(12, 9), 10.0, V(0.6, 0.8)]],
		"near_hind": [V(70, 126), V(88, 130), V(99, 133), 9.5, 7.5, 6.5, V(103, 133), V(4.5, 7), -60.0],
		"head": [("t_guarda_esp" if olha else "t_guarda"), Vector2i((48 if olha else 70) + int(px * 0.5), 62)],
		"near_front": [V(78 + px * 0.4, 90), V(90 + px * 0.7, 98), V(94 + px, 100 - px * 0.3), 8.5, 7, 6.5, V(97 + px, 100 - px * 0.3), V(5, 5.5), 0.0],
		"extra": [[U.LOG, lc, V(5, 15), tilt, V(0, 1), "wood"]],
		"fita": [0.76, 0.86, V(92 + px, 104)],
		"franja": [8, 0.45], "seed": 8,
		"tracos": [["crista", [V(58, 84), V(62, 78), V(68, 76)]], ["mecha", [V(66, 92), V(64, 98)]], ["dobra", [V(70, 112), V(78, 116)]]],
		"garras": [[V(97 + px, 100 - px * 0.3), 4.0, V(1, 0.2), 3, 50.0, 3.0, 25.0], [V(104, 128), 4.0, V(0.6, -1), 3, 40.0, 3.0, 20.0]],
	}
	return P

## Anéis e casca do tronco por cima (depois do volume): topo claro com anéis, rachaduras escuras.
func tronco_detalhe(c: Vector2) -> void:
	for x in range(int(c.x) - 4, int(c.x) + 5):
		var y := int(c.y) - 14
		var i: int = y * U.W + x
		if U.inb(x, y) and U.lab[i] == U.LOG:
			U.outc[i] = "cream" if absi(x - int(c.x)) < 3 else "g3"
	for k in [-6, 1, 7]:
		var y2: int = int(c.y) + k
		for x in range(int(c.x) - 3, int(c.x) + 4):
			var i2: int = y2 * U.W + x
			if U.inb(x, y2) and U.lab[i2] == U.LOG and (x + k) % 3 != 0:
				U.darken(i2)

# ================================================================================================ saída
func flipped(im: Image) -> Image:
	var c: Image = im.duplicate()
	c.flip_x()
	return c

func scaled(im: Image, k: int) -> Image:
	var b: Image = im.duplicate()
	b.resize(im.get_width() * k, im.get_height() * k, Image.INTERPOLATE_NEAREST)
	return b

func blit(dst: Image, src: Image, x: int, y: int) -> void:
	dst.blend_rect(src, Rect2i(Vector2i.ZERO, src.get_size()), Vector2i(x, y))

func txt(im: Image, s: String, x: int, y: int, c := "cream") -> void:
	L.text(im, s, x, y, c, 1, "ink")

func strip(frames: Array, w: int, h: int) -> Image:
	var im := Image.create_empty(w * frames.size(), h, false, Image.FORMAT_RGBA8)
	for k in frames.size():
		blit(im, frames[k], k * w, 0)
	return im

func rel(p: Vector2) -> Array:
	return [int(round(DX - p.x)), int(round(p.y - 138))]

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	R = args[0].replace("\\", "/").trim_suffix("/") + "/"
	var out := R
	if args.size() > 1:
		out = args[1].replace("\\", "/").trim_suffix("/") + "/"
	L = load(R + "tools/art/pixel_lib.gd").new()
	U = load(R + "tools/art/urso10d_lib.gd").new(L)
	montar()
	var pal := {}
	for kk in L.PAL_HEX:
		pal[L.PAL_HEX[kk]] = true
	var dir := out + "assets/sprites/opponents/" + OPP + "/"
	DirAccess.make_dir_recursive_absolute(dir)
	var reg := {"_sobre": "Fase 10d1 (Artista de Personagens): registro das folhas do URSO (opp_sec_urso) para o UI/UX copiar no manifest (sprites.<chave>). Gerado por tools/art/make_sprites_fase10d_urso.gd + urso10d_lib.gd. Quadro 176x144, pivô (95,138) = sola entre as patas de trás; virado para a ESQUERDA. hit_point, hands e head_at relativos ao pivô, já virados. NÃO foi registrado no manifest.", "sprites": {}}
	var folhas := []   # [nome, quadros (Image virados), fps, extra]
	var fora := 0
	for a in anims:
		var nome: String = a[0]
		var frs := []
		var hands := []
		var heads := []
		var bocas := []
		var alturas := []
		for P in a[1]:
			U.build(P)
			var im: Image = flipped(U.render())
			var bb: Rect2i = U.bbox_corpo()
			alturas.append(138 - (bb.position.y + 1) + 1)
			for y in FH:
				for x in FW:
					var c := im.get_pixel(x, y)
					if c.a > 0.0 and not pal.has(c.to_html(false)):
						fora += 1
			frs.append(im)
			var hr: Rect2i = U.head_rect
			heads.append(rel(Vector2(hr.position) + Vector2(hr.size) * 0.5))
			bocas.append(rel(Vector2(hr.position) + Vector2(hr.size.x - 2, 16)))
			var hfp: Vector2 = U.paws.get(U.NEAR_FRONT, Vector2(DX, 138))
			var hbp: Vector2 = U.paws.get(U.FAR_FRONT, Vector2(DX, 138))
			hands.append({"hand_front": rel(hfp), "hand_back": rel(hbp)})
		var key := "%s_%s" % [OPP, nome]
		strip(frs, FW, FH).save_png(dir + key + ".png")
		var ex: Dictionary = a[3]
		var e := {"action": nome, "facing": "esquerda", "file": "res://assets/sprites/opponents/%s/%s.png" % [OPP, key],
			"frame_size": [FW, FH], "frames": frs.size(), "fps": a[2], "pivot": [PIV.x, PIV.y], "loop": bool(ex.get("loop", false)),
			"hands": hands, "head_at": heads, "note": "ARMANDO PARDO (urso-pardo de verdade, sem roupa; brinco amarelo de inscrito na orelha, fita velha no punho da frente). " + str(ex.get("_ideia", ""))}
		if nome in ["open", "tired"]:
			e["breath_at"] = bocas
		for k2 in ["hit_frame", "hit_point", "ground_frame", "hold_last"]:
			if ex.has(k2):
				e[k2] = ex[k2]
		if ex.has("hit_point"):
			e["hit_point_note"] = "Ponto do contato relativo ao pivô (já no lado certo). fx_fight_hit/crit aqui."
		reg.sprites[key] = e
		folhas.append([nome, frs, a[2], ex])
		print("%s: %d quadros a %.1f fps, altura do corpo (px) %s" % [key, frs.size(), float(a[2]), str(alturas)])
		e["body_height_px"] = alturas
	# ---- poses do storyboard (§8.1) -> folha e quadro; tempos do aviso
	var sbm := {}
	for f in folhas:
		var sb: Array = (f[3] as Dictionary).get("sb", [])
		for k3 in sb.size():
			if not sbm.has(sb[k3]):
				sbm[sb[k3]] = {"sprite": "%s_%s" % [OPP, f[0]], "frame": (k3 if sb.size() > 1 else -1)}
	sbm["patada_a"] = {"sprite": OPP + "_heavy", "frame": 1}
	sbm["patada_b"] = {"sprite": OPP + "_heavy", "frame": 2}
	sbm["desce"] = {"sprite": OPP + "_heavy", "frame": 3}
	sbm["arranha_b"] = {"sprite": OPP + "_jab", "frame": 1}
	sbm["ko_chao"] = {"sprite": OPP + "_ko", "frame": 4}
	sbm["tronco"] = {"sprite": "bear_partner_idle", "frame": -1}
	sbm["reage"] = {"sprite": "bear_partner_react", "frame": -1}
	sbm["bafo"] = {"sprite": OPP + "_fx_breath", "frame": -1}
	reg["storyboard_poses"] = sbm
	reg["_tempos"] = "Aviso (stand_s 1,0 s, storyboard §3.2): stand_up 1 quadro (0,15 s) + stand em loop até T-0,15 + heavy a partir de T-0,1 (hit_frame 1 a 10 fps: o 'arma' é o quadro 0 e o contato cai em T). Depois do contato: patada_b e desce (0,2 s), e 'open' em loop até T+1,0, 'close' (0,1 s) e 'idle'. A cabeça em pé fica na MESMA altura em stand, arm e hit_stand (o EM PÉ! tem y fixo): head_at dos quadros. 'frame': -1 = a folha toda."
	# ---- retrato 32x32 (virado para a DIREITA, como os outros) e a silhueta com UMA pista: o brinco amarelo
	U.build(Q())
	var g: Image = U.render()
	var por: Image = g.get_region(Rect2i(111, 88, 32, 32))
	var bg := Image.create_empty(32, 32, false, Image.FORMAT_RGBA8)
	blit(bg, por, 0, 0)
	bg.save_png(out + "assets/sprites/opponents/portrait_%s.png" % OPP)
	var sil: Image = bg.duplicate()
	for y in 32:
		for x in 32:
			var c := sil.get_pixel(x, y)
			if c.a == 0.0:
				continue
			var nm := c.to_html(false)
			if nm == L.PAL_HEX["ink"] or nm == L.PAL_HEX["y1"] or (nm == L.PAL_HEX["y0"] and _eh_brinco(bg, x, y)):
				continue
			sil.set_pixel(x, y, L.col("d1"))
	sil.save_png(out + "assets/sprites/opponents/portrait_%s_silhouette.png" % OPP)
	reg.sprites["portrait_" + OPP] = {"file": "res://assets/sprites/opponents/portrait_%s.png" % OPP, "frame_size": [32, 32], "frames": 1, "fps": 0, "facing": "direita",
		"note": "Retrato 32x32 (recorte do próprio sprite de luta, a cabeça da guarda), virado para a DIREITA (no HUD o adversário usa flip_h)."}
	reg.sprites["portrait_%s_silhouette" % OPP] = {"file": "res://assets/sprites/opponents/portrait_%s_silhouette.png" % OPP, "frame_size": [32, 32], "frames": 1, "fps": 0,
		"note": "Silhueta do Dossiê/cartão antes de vencer: o retrato pintado de escuro com o contorno e UMA pista: o BRINCO AMARELO de inscrito na orelha."}
	# ---- templo
	var tdir := out + "assets/sprites/temple/"
	DirAccess.make_dir_recursive_absolute(tdir)
	var tid := []
	for push in [0.0, 3.0, 6.0, 3.0]:
		tid.append(_templo(SENTADO(push)))
	var trc := [_templo(SENTADO(0.0, true)), _templo(SENTADO(0.0, true))]
	strip(tid, TW, TH).save_png(tdir + "bear_partner_idle.png")
	strip(trc, TW, TH).save_png(tdir + "bear_partner_react.png")
	reg.sprites["bear_partner_idle"] = {"file": "res://assets/sprites/temple/bear_partner_idle.png", "frame_size": [TW, TH], "frames": 4, "fps": 4.0, "loop": true,
		"pivot": [TPIV.x, TPIV.y], "facing": "esquerda",
		"note": "Urso no templo (só enfeite, design §7, storyboard §6.2 tronco): sentado nas ancas, EMPURRA um tronco velho em pé (o tronco tomba para longe e volta), em loop, 4 quadros a 4 fps. Baque de madeira no quadro 2. Tamanho das pessoas das salas (~66 px). Pivô (56,92) = no chão, sob o traseiro. Sem variação por hora do dia (o UI/UX decide se escurece à noite como as pessoas)."}
	reg.sprites["bear_partner_react"] = {"file": "res://assets/sprites/temple/bear_partner_react.png", "frame_size": [TW, TH], "frames": 2, "fps": 5.0, "loop": false,
		"pivot": [TPIV.x, TPIV.y], "facing": "esquerda",
		"note": "Reação ao crítico do clique (storyboard §6.2 reage, 2 quadros, 0,4 s): vira a cabeça para o outro lado (para o saco, se o canto dele for à direita do saco) e volta ao bear_partner_idle. No máximo 1 vez a cada 1,5 s."}
	var jf := FileAccess.open(out + "tools/art/fase10d_urso_sprites.json", FileAccess.WRITE)
	if jf == null:
		DirAccess.make_dir_recursive_absolute(out + "tools/art/")
		jf = FileAccess.open(out + "tools/art/fase10d_urso_sprites.json", FileAccess.WRITE)
	jf.store_string(JSON.stringify(reg, "\t", false))
	jf.close()
	print("cores fora da paleta: ", fora)
	# ---- bafo (efeito separado do 'open'): nuvenzinha que sai da boca, cresce e some (3 quadros)
	for k in 3:
		var b := Image.create_empty(BFW, BFH, false, Image.FORMAT_RGBA8)
		var rr := 2.0 + k * 1.6
		var cx := 4.0 + k * 3.0
		var cy := 7.0 - k * 1.0
		for yy in BFH:
			for xx in BFW:
				var d := Vector2((xx + 0.5 - cx) / (rr * 1.3), (yy + 0.5 - cy) / rr).length()
				var d2 := Vector2((xx + 0.5 - cx - rr * 0.8) / rr, (yy + 0.5 - cy + rr * 0.4) / (rr * 0.8)).length()
				var dd := minf(d, d2)
				if dd > 1.0:
					continue
				if k == 2 and U.hashf(xx, yy, 5) < 0.45:
					continue
				if k == 1 and dd > 0.75 and U.hashf(xx, yy, 6) < 0.4:
					continue
				b.set_pixel(xx, yy, L.col("white" if dd < 0.45 and k < 2 else "g3"))
		b.flip_x()
		bafo.append(b)
	var bs := strip(bafo, BFW, BFH)
	bs.save_png(dir + "fx_urso_breath.png")
	var bk := "%s_fx_breath" % OPP
	reg.sprites[bk] = {"file": "res://assets/sprites/opponents/%s/fx_urso_breath.png" % OPP, "frame_size": [BFW, BFH], "frames": 3, "fps": 8.0, "loop": false,
		"pivot": [BFW - 2, 7], "facing": "esquerda",
		"note": "Bafo do 'open' (storyboard D2): tocar a cada 0,4 s com o pivô em breath_at do quadro do open (já virado: a nuvem sai da boca para a esquerda e sobe)."}
	prancha(folhas, tid, trc, bg, sil, out)
	quit()

func _eh_brinco(im: Image, x: int, y: int) -> bool:
	var y1: String = L.PAL_HEX["y1"]
	for dy in range(-2, 3):
		for dx in range(-2, 3):
			var xx := x + dx
			var yy := y + dy
			if xx >= 0 and yy >= 0 and xx < im.get_width() and yy < im.get_height() and im.get_pixel(xx, yy).to_html(false) == y1:
				return true
	return false

func _templo(P: Dictionary) -> Image:
	U.build(P)
	var lc: Vector2 = P.extra[0][1]
	tronco_detalhe(lc)
	var im: Image = flipped(U.render())
	# recorte: pivô do templo (56,92) <- ponto (64, 136) do desenho (sob o traseiro), já espelhado (x = 175 - 64 = 111)
	return im.get_region(Rect2i(111 - TPIV.x, 136 - TPIV.y, TW, TH))

# ================================================================================================ prancha de conferência
func _rotulo(f: Array) -> String:
	var ex: Dictionary = f[3]
	var sb := ""
	if ex.has("sb") and (ex.sb as Array).size() > 0:
		sb = " [" + ", ".join(PackedStringArray(ex.sb)).to_upper() + "]"
	return "%s %dQ %.0fFPS%s" % [str(f[0]).to_upper(), (f[1] as Array).size(), float(f[2]), sb]

func prancha(folhas: Array, tid: Array, trc: Array, por: Image, sil: Image, out: String) -> void:
	# recorte comum (a área usada por qualquer quadro)
	var x0 := FW
	var y0 := FH
	var x1 := 0
	for f in folhas:
		for im in f[1]:
			var r: Rect2i = (im as Image).get_used_rect()
			x0 = mini(x0, r.position.x); y0 = mini(y0, r.position.y); x1 = maxi(x1, r.end.x)
	var cr := Rect2i(x0 - 1, y0 - 1, x1 - x0 + 2, FH - y0 + 3)
	var cw := cr.size.x
	var ch := cr.size.y
	var MAXW := 1560
	# posições dos blocos (fluxo com quebra)
	var pos := []
	var x := 6
	var y := 30
	var bh := ch + 24
	for f in folhas:
		var bw: int = maxi((f[1] as Array).size() * (cw + 2) + 10, L.text_w(_rotulo(f)) + 14)
		if x + bw > MAXW:
			x = 6
			y += bh
		pos.append(Vector2i(x, y))
		x += bw
	var ty := y + bh + 4
	var H2 := ty + 16 + TH * 2 + 8 + 32 * 4 + 22
	var im := Image.create_empty(MAXW, H2, false, Image.FORMAT_RGBA8)
	im.fill(L.col("d1"))
	L.text(im, "10D1 - FOLHA DO URSO OPP_SEC_URSO (ARMANDO PARDO), 1X. QUADRO 176X144, PIVÔ 95,138, VIRADO PARA A ESQUERDA. VERMELHO = CHÃO; MOLDURA AMARELA = QUADRO DO CONTATO (HIT_FRAME); ENTRE [ ] = NOME DA POSE NO STORYBOARD", 6, 6, "y1", 1, "ink")
	L.text(im, "GERADO POR CÓDIGO: tools/art/make_sprites_fase10d_urso.gd + urso10d_lib.gd (O CORPO DA AMOSTRA V2 APROVADA). REGISTRO PARA O MANIFEST: tools/art/fase10d_urso_sprites.json", 6, 16, "g3", 1, "ink")
	for n in folhas.size():
		var f: Array = folhas[n]
		var p: Vector2i = pos[n]
		var ex: Dictionary = f[3]
		txt(im, _rotulo(f), p.x, p.y, "y1")
		for k in (f[1] as Array).size():
			var xx := p.x + k * (cw + 2)
			var yy := p.y + 11
			L.R(im, xx, yy, cw, ch, "b0")
			L.R(im, xx, yy + (138 - cr.position.y) + 1, cw, 1, "r1")
			im.blend_rect(f[1][k], cr, Vector2i(xx, yy))
			if ex.has("hit_frame") and int(ex.hit_frame) == k:
				for e2 in [[xx - 1, yy - 1, cw + 2, 1], [xx - 1, yy + ch, cw + 2, 1], [xx - 1, yy - 1, 1, ch + 2], [xx + cw, yy - 1, 1, ch + 2]]:
					L.R(im, e2[0], e2[1], e2[2], e2[3], "y1")
	txt(im, "TEMPLO (2X): BEAR_PARTNER_IDLE [TRONCO] 4Q 4FPS E BEAR_PARTNER_REACT [REAGE] 2Q. RETRATO E SILHUETA 32X32 (4X). BAFO FX_URSO_BREATH (4X)", 6, ty, "y1")
	var xx2 := 6
	for t in tid + trc:
		var card := Image.create_empty(TW, TH, false, Image.FORMAT_RGBA8)
		card.fill(L.col("g0"))
		L.R(card, 0, TPIV.y + 1, TW, TH - TPIV.y - 1, "br0")
		blit(card, t, 0, 0)
		blit(im, scaled(card, 2), xx2, ty + 12)
		xx2 += TW * 2 + 6
	var ry := ty + 12 + TH * 2 + 8
	blit(im, scaled(por, 4), 6, ry)
	blit(im, scaled(sil, 4), 6 + 32 * 4 + 6, ry)
	var bx := 6 + (32 * 4 + 6) * 2
	ty = ry - 12
	for k in bafo.size():
		var bc := Image.create_empty(BFW, BFH, false, Image.FORMAT_RGBA8)
		bc.fill(L.col("b0"))
		blit(bc, bafo[k], 0, 0)
		blit(im, scaled(bc, 4), bx + k * (BFW * 4 + 4), ty + 12)
	DirAccess.make_dir_recursive_absolute(out + "docs/arte/mockups/")
	im.save_png(out + "docs/arte/mockups/fase10d_urso_folha.png")
	print("prancha ", im.get_size())
