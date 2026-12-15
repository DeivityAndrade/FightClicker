extends SceneTree
## Fase 10e1 (Artista de Personagens): CONCEITO do MESTRE IMPOSSÍVEL "O MESTRE E A SOMBRA" (3 propostas) + AMOSTRA de luta
## da recomendada (guarda, golpe, eco da sombra 0,5 s depois, janela) e o quadro no hangar. Só mockup: NÃO registra nada
## no manifest e NÃO gera a folha. Escopo: docs/fases/fase10e-escopo.md §3.1 e E2 (a), aprovada pelo dono.
##
## As 3 propostas (todas "feitas aqui"):
##  A. O VIGIA: vigia noturno de galpão há 40 anos; treinou toda noite contra a própria sombra debaixo da lâmpada do
##     pátio. Alto, seco, capa cáqui de vigia, quepe azul desbotado, lanterna de latão no cinto, mãos enfaixadas.
##     Sombra lilás pontilhada. Sinal: a lanterna do cinto acende e a sombra descola do chão.
##  B. O FAIXA DESBOTADA: velho baixo e largo, uniforme de treino de algodão cru remendado; a faixa dele desbotou até o
##     cinza. A sombra é preta com contorno claro e a faixa DELA continua preta (é a piada). Descalço.
##  C. O PEQUENO: senhor baixinho de camisa social, óculos redondos e sapato engraxado; a sombra cresceu de tanto treinar e
##     tem 1,5 vez o tamanho dele (azul-noite).
##
## Rodar headless de uma pasta temporária com project.godot vazio:
##   godot --headless --path <tmp> --script <repo>/tools/art/make_conceito_fase10e1_mestre.gd -- <repo> [<saida>]
## Lê docs/arte/mockups/fase10d_arena_b_hangar_sem_urso.png (arena aprovada, com o lutador) e
## assets/sprites/fight/fight_player_idle_disc.png (escala). Grava em <saida>/docs/arte/mockups/:
##   fase10e1_mestre_conceito.png (640x360), fase10e1_mestre_conceito_x3.png, fase10e1_mestre_amostra.png (640x360),
##   fase10e1_mestre_amostra_x3.png, fase10e1_mestre_hangar.png (640x360, o eco) e fase10e1_mestre_hangar_x3.png.

var L
var M
var R := ""
const GY := 146

func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)

# ================================================================================================ poses (virado p/ direita)
func pose_a_guarda() -> Dictionary:
	return {
		"hip": V(118, 97), "hipN": V(122, 98), "hipF": V(114, 97),
		"fN": V(140, 141), "fF": V(97, 141),
		"peito": [V(120, 71), V(11, 10.5), -6.0], "barriga": [V(118, 85), V(9.5, 8.5)],
		"shN": V(125, 62), "shF": V(113, 61),
		"pescoco": [V(121, 58), V(123, 52)], "cab": Vector2i(112, 37),
		"hN": V(150, 63), "sN": -1.0, "maoN": "faca",
		"hF": V(135, 72), "sF": -1.0, "maoF": "punho",
	}

func pose_a_golpe() -> Dictionary:
	# direto longo: o pé da frente avança, o de trás empurra (calcanhar no ar), o tronco vai junto; a outra mão volta ao
	# quadril; a lanterna acende (o sinal)
	return {
		"hip": V(124, 99), "hipN": V(128, 100), "hipF": V(120, 99),
		"fN": V(148, 141), "fF": V(97, 138), "calcF": 1.0,
		"peito": [V(127, 73), V(11, 10.5), -14.0], "barriga": [V(124, 87), V(9.5, 8.5)],
		"shN": V(133, 64), "shF": V(120, 62),
		"pescoco": [V(129, 60), V(132, 54)], "cab": Vector2i(121, 39), "head_rows": M.HEAD_A_GOLPE,
		"hN": V(172, 63), "sN": -1.0, "maoN": "punho",
		"hF": V(123, 85), "sF": -1.0, "maoF": "punho",
		"lanterna": true,
	}

func pose_a_eco() -> Dictionary:
	# 0,5 s depois: ele já voltou à guarda, parado, a lanterna ainda acesa; quem bate é a sombra
	var P := pose_a_guarda()
	P["lanterna"] = true
	return P

func pose_a_janela() -> Dictionary:
	# a sombra volta ao chão: ele fica de pé, mãos soltas, olhos fechados, esperando ela deitar (a guarda aberta)
	return {
		"hip": V(119, 94), "hipN": V(123, 95), "hipF": V(115, 94),
		"fN": V(133, 141), "fF": V(105, 141),
		"peito": [V(120, 68), V(11, 10.5), -2.0], "barriga": [V(119, 82), V(9.5, 8.5)],
		"shN": V(125, 59), "shF": V(114, 58),
		"pescoco": [V(121, 55), V(122, 49)], "cab": Vector2i(112, 34), "head_rows": M.HEAD_A_FECHA,
		"hN": V(131, 89), "sN": -1.0, "maoN": "solta",
		"hF": V(119, 89), "sF": -1.0, "maoF": "solta",
	}

func pose_b_guarda() -> Dictionary:
	return {
		"hip": V(118, 104), "hipN": V(123, 105), "hipF": V(113, 104),
		"fN": V(138, 141), "fF": V(98, 141),
		"peito": [V(120, 80), V(14, 12), -6.0], "barriga": [V(118, 93), V(12, 9.5)],
		"shN": V(127, 70), "shF": V(111, 68),
		"pescoco": [V(121, 66), V(123, 62)], "cab": Vector2i(111, 47),
		"hN": V(146, 71), "sN": -1.0, "maoN": "punho",
		"hF": V(134, 80), "sF": -1.0, "maoF": "punho",
	}

func pose_c_guarda() -> Dictionary:
	return {
		"hip": V(118, 111), "hipN": V(121, 112), "hipF": V(115, 111),
		"fN": V(131, 141), "fF": V(105, 141),
		"peito": [V(119, 93), V(9, 8), -4.0], "barriga": [V(118, 103), V(8.5, 7)],
		"shN": V(123, 86), "shF": V(114, 85),
		"pescoco": [V(120, 83), V(121, 79)], "cab": Vector2i(112, 66),
		"hN": V(138, 87), "sN": -1.0, "maoN": "faca",
		"hF": V(129, 93), "sF": -1.0, "maoF": "punho",
	}

# ================================================================================================ montagem de um quadro
## devolve [quadro espelhado (sombra + mestre), só o mestre espelhado, ponto do golpe da sombra (espelhado) ou null]
func quadro(st: String, P: Dictionary, SP, dx: float, k: float, esc: float, piv: Vector2, vazio := 0.0, eco := false, estica := 1.0, alvo = null) -> Array:
	var sh: Image = null
	var punho = null
	if SP != null:
		var Q: Dictionary = M.escala_pose(SP, esc, piv)
		Q["estica"] = estica
		if alvo != null:
			Q["hN"] = (alvo as Vector2) - V(dx, 0)
		var mk: Array = M.mascara(st, Q)
		var aN: Array = M.ult.aN
		var d: Vector2 = ((aN[1] as Vector2) - (aN[0] as Vector2)).normalized()
		punho = (aN[1] as Vector2) + d * 3.0 + V(dx, 0)
		sh = M.sombra(st, mk, dx, k, piv.x, vazio)
		if eco:
			M.eco_fx(sh, st, punho)
	M.build(st, P)
	var fr: Image = M.render()
	var tudo: Image = fr if sh == null else M.compor(sh, fr)
	var pf = null
	if punho != null:
		pf = V(M.W - 1 - (punho as Vector2).x, (punho as Vector2).y)
	return [M.flipped(tudo), M.flipped(fr), pf]

func blit(dst: Image, src: Image, x: int, y: int) -> void:
	dst.blend_rect(src, Rect2i(Vector2i.ZERO, src.get_size()), Vector2i(x, y))

func blit_r(dst: Image, src: Image, r: Rect2i, x: int, y: int) -> void:
	dst.blend_rect(src, r, Vector2i(x, y))

func txt(im: Image, s: String, x: int, y: int, c := "cream") -> void:
	L.text(im, s, x, y, c, 1, "ink")

func cartao(fr: Image, r: Rect2i, k: int, fundo := "b0") -> Image:
	var card := Image.create_empty(r.size.x, r.size.y, false, Image.FORMAT_RGBA8)
	card.fill(L.col(fundo))
	var gy := GY + 1 - r.position.y
	if gy < r.size.y:
		L.R(card, 0, gy, r.size.x, r.size.y - gy, "d1")
	blit_r(card, fr, r, 0, 0)
	return M.scaled(card, k)

func quebra(s: String, w: int) -> Array:
	var out := []
	var cur := ""
	for wd in s.split(" "):
		var t := wd if cur == "" else cur + " " + wd
		if L.text_w(t) > w and cur != "":
			out.append(cur)
			cur = wd
		else:
			cur = t
	if cur != "":
		out.append(cur)
	return out

func conferir_paleta(fr: Array, nomes: Array) -> void:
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

func altura(im: Image) -> int:
	return GY - M.bbox(im).position.y + 1

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	R = args[0].replace("\\", "/").trim_suffix("/") + "/"
	var out := R
	if args.size() > 1:
		out = args[1].replace("\\", "/").trim_suffix("/") + "/"
	var mock := out + "docs/arte/mockups/"
	DirAccess.make_dir_recursive_absolute(mock)
	L = load(R + "tools/art/pixel_lib.gd").new()
	M = load(R + "tools/art/mestre10e1_lib.gd").new(L)
	var W: int = M.W
	var player := Image.load_from_file(R + "assets/sprites/fight/fight_player_idle_disc.png").get_region(Rect2i(0, 0, 112, 104))
	var pb: Rect2i = M.bbox(player)
	var p_alt := 98 - pb.position.y + 1

	# ------------------------------------------------------------------------------------------- CONCEITO
	var est := ["A", "B", "C"]
	var titulos := ["A. O VIGIA", "B. O FAIXA DESBOTADA", "C. O PEQUENO"]
	var poses := [pose_a_guarda(), pose_b_guarda(), pose_c_guarda()]
	var escs := [1.12, 1.12, 1.55]
	var dxs := [-18.0, -18.0, -16.0]
	var cf := []
	var cm := []
	var calt := []
	for k in 3:
		var P: Dictionary = poses[k]
		var piv := V(((P.fN as Vector2).x + (P.fF as Vector2).x) * 0.5, GY)
		var Pm: Dictionary = P.duplicate()
		if k == 0:
			Pm["lanterna"] = true
		var q: Array = quadro(est[k], Pm, P, dxs[k], 1.0, escs[k], piv)
		cf.append(q[0])
		cm.append(q[1])
		calt.append(altura(q[1]))
		print("%s: mestre %d px, com a sombra %d px" % [titulos[k], calt[k], altura(q[0])])
	conferir_paleta(cf, titulos)
	var linhas := [
		"VIGIA NOTURNO DE GALPÃO HÁ 40 ANOS; TREINOU TODA NOITE CONTRA A SOMBRA, DEBAIXO DA LÂMPADA DO PÁTIO, ATÉ ELA APRENDER. JAQUETA CÁQUI, QUEPE, LANTERNA NO CINTO. SINAL: A LANTERNA ACENDE E A SOMBRA DESCOLA DO CHÃO. SOMBRA LILÁS: NÃO SE CONFUNDE COM VOCÊ NEM COM O FUNDO.",
		"O MESTRE \"DE SEMPRE\": BAIXO, LARGO, UNIFORME DE ALGODÃO REMENDADO, DESCALÇO. TREINOU TANTO QUE A FAIXA DESBOTOU ATÉ O CINZA; A DA SOMBRA CONTINUA PRETA. LÊ BEM, MAS É O MAIS PERTO DE \"MESTRE DE FILME\" E A SOMBRA PRETA SOME NA PLATEIA ESCURA.",
		"SENHOR BAIXINHO DE CAMISA SOCIAL E ÓCULOS; A SOMBRA CRESCEU DE TANTO TREINAR E TEM 1,5 VEZ O TAMANHO DELE. A MAIS ENGRAÇADA E A MAIS IMPACTANTE, MAS A SOMBRA GRANDE PARECE OUTRO ADVERSÁRIO E COBRE A ARENA: ARRISCA A LUTA CLARA.",
	]
	var im := Image.create_empty(640, 536, false, Image.FORMAT_RGBA8)
	im.fill(L.col("d1"))
	L.text(im, "10E1 - O MESTRE E A SOMBRA: 3 PROPOSTAS (MESTRE EM GUARDA + SOMBRA DE PÉ; 2X EM CIMA, 1X EMBAIXO)", 6, 4, "y1", 1, "ink")
	var colw := 210
	for k in 3:
		var x0 := 4 + k * (colw + 2)
		L.R(im, x0, 14, colw, 374, "b0")
		txt(im, titulos[k], x0 + 4, 17, "y1")
		if k == 0:
			L.R(im, x0 + colw - L.text_w("RECOMENDADO") - 10, 15, L.text_w("RECOMENDADO") + 6, 10, "gr1")
			txt(im, "RECOMENDADO", x0 + colw - L.text_w("RECOMENDADO") - 7, 16, "white")
		var bb: Rect2i = M.bbox(cf[k])
		var cw := 100
		var cx0 := bb.position.x + bb.size.x / 2 - cw / 2
		var top := GY - 126
		var crop := Rect2i(cx0, top, cw, GY + 4 - top)
		var c2 := cartao(cf[k], crop, 2)
		blit(im, c2, x0 + 5, 28)
		var ty := 28 + c2.get_height() + 3
		var et := "MESTRE %d PX (LUTADOR %d PX)" % [calt[k], p_alt]
		txt(im, et, x0 + 4, ty, "g3")
		ty += 11
		var j := 0
		for ln in quebra(linhas[k], colw - 8):
			txt(im, ln, x0 + 4, ty + j * 10, "cream")
			j += 1
	# 1x: o lutador e as três propostas lado a lado, no tamanho real
	var fy := 392
	L.R(im, 4, fy, 632, 140, "b0")
	var fch := fy + 140 - 12
	L.R(im, 4, fch + 1, 632, 11, "d1")
	txt(im, "1X - TAMANHO REAL, AO LADO DO LUTADOR", 8, fy + 3, "y1")
	var px0 := 40
	blit_r(im, player, pb, px0, fch - (98 - pb.position.y))
	px0 += pb.size.x + 40
	for k in 3:
		var r1: Rect2i = M.bbox(cf[k])
		blit_r(im, cf[k], r1, px0, fch - (GY - r1.position.y))
		txt(im, titulos[k], px0 + r1.size.x / 2 - L.text_w(titulos[k]) / 2, fch + 2, "g3")
		px0 += r1.size.x + 50
	im.save_png(mock + "fase10e1_mestre_conceito.png")
	# 3x
	var cards := []
	var tw := 0
	var th := 0
	for k in 3:
		var bb: Rect2i = M.bbox(cf[k]).grow(5)
		bb.size.y = GY + 4 - bb.position.y
		var c3 := cartao(cf[k], bb, 3)
		cards.append(c3)
		tw += c3.get_width() + 6
		th = maxi(th, c3.get_height())
	var f3 := Image.create_empty(tw + 6, th + 22, false, Image.FORMAT_RGBA8)
	f3.fill(L.col("d1"))
	var xx := 6
	for k in 3:
		var c3: Image = cards[k]
		blit(f3, c3, xx, 18 + th - c3.get_height())
		txt(f3, "3X " + titulos[k] + " (%d PX)" % calt[k], xx + 2, 5, "y1")
		xx += c3.get_width() + 6
	f3.save_png(mock + "fase10e1_mestre_conceito_x3.png")

	# ------------------------------------------------------------------------------------------- AMOSTRA (A)
	var g := pose_a_guarda()
	var piv := V(((g.fN as Vector2).x + (g.fF as Vector2).x) * 0.5, GY)
	var golpe := pose_a_golpe()
	var alvo := V(176, 63)    # onde o punho do mestre bate (espaço de desenho)
	var seq := [
		# nome, pose do mestre, pose da sombra, dx, k, escala, vazio, eco, estica
		["GUARDA", g, g, -4.0, 0.14, 1.12, 0.1, false, 1.0],
		["GOLPE (0 S)", golpe, g, -14.0, 0.5, 1.12, 0.0, false, 1.0],
		["ECO (+0,5 S)", pose_a_eco(), golpe, -16.0, 1.0, 1.12, 0.0, true, 1.4],
		["JANELA", pose_a_janela(), g, -8.0, 0.26, 1.12, 0.3, false, 1.0],
	]
	var fr := []
	var so := []
	var nomes := []
	var alt := []
	var punhos := []
	for s in seq:
		var q: Array = quadro("A", s[1], s[2], s[3], s[4], s[5], piv, s[6], s[7], s[8], alvo if s[7] else null)
		fr.append(q[0]); so.append(q[1]); nomes.append(s[0]); alt.append(altura(q[1])); punhos.append(q[2])
	conferir_paleta(fr, nomes)
	var pivo_x := W - 1 - int(piv.x)
	print("pivô espelhado: ", pivo_x, ",", GY, "  punho do mestre (espelhado): ", W - 1 - 176, ",63  punho da sombra: ", punhos[2])

	var hangar0 := Image.load_from_file(R + "docs/arte/mockups/fase10d_arena_b_hangar_sem_urso.png")
	hangar0.convert(Image.FORMAT_RGBA8)
	var cx := 360
	var feet_y := 318
	var hang := []
	for k in 4:
		var hg: Image = hangar0.duplicate()
		blit(hg, fr[k], cx - pivo_x, feet_y - GY)
		hang.append(hg)
	(hang[2] as Image).save_png(mock + "fase10e1_mestre_hangar.png")
	M.scaled((hang[2] as Image).get_region(Rect2i(256, 176, 180, 150)), 3).save_png(mock + "fase10e1_mestre_hangar_x3.png")

	var am := Image.create_empty(640, 360, false, Image.FORMAT_RGBA8)
	am.fill(L.col("d1"))
	L.text(am, "10E1 - AMOSTRA: O VIGIA E A SOMBRA (GUARDA, GOLPE, ECO 0,5 S DEPOIS, JANELA)", 6, 4, "y1", 1, "ink")
	var sub := "VIRADO PARA A ESQUERDA, COMO NO JOGO"
	txt(am, sub, 636 - L.text_w(sub), 4, "g2")
	var ax := 4
	var ay := 14
	var aw := 632
	var ah := 150
	var chao2 := ay + ah - 22
	L.R(am, ax, ay, aw, ah, "b0")
	L.R(am, ax, chao2 + 1, aw, ay + ah - chao2 - 1, "d1")
	txt(am, "1X - TAMANHO REAL", ax + 4, ay + 3, "y1")
	var rs := []
	var larg := pb.size.x
	for k in 4:
		var r: Rect2i = M.bbox(fr[k])
		r.size.y = GY + 4 - r.position.y
		rs.append(r)
		larg += r.size.x
	var gap := (aw - 16 - larg) / 4
	xx = ax + 8
	blit_r(am, player, pb, xx, chao2 - (98 - pb.position.y))
	var pl := "LUTADOR %d PX" % p_alt
	txt(am, pl, maxi(ax + 3, xx + pb.size.x / 2 - L.text_w(pl) / 2), chao2 + 4, "g3")
	xx += pb.size.x + gap
	var xs := []
	for k in 4:
		var r2: Rect2i = rs[k]
		blit_r(am, fr[k], r2, xx, chao2 - (GY - r2.position.y))
		var nm: String = nomes[k]
		txt(am, nm, xx + r2.size.x / 2 - L.text_w(nm) / 2, chao2 + 4, "y1")
		xs.append(xx + r2.size.x / 2)
		xx += r2.size.x + gap
	# linha do tempo
	var ly := chao2 + 15
	L.R(am, xs[0], ly, xs[3] - xs[0], 1, "g1")
	var marcas := ["SOMBRA NO CHÃO", "LUZ ACENDE, SOMBRA SOBE", "A SOMBRA REPETE", "SOMBRA DEITA: BATA!"]
	for k in 4:
		L.R(am, xs[k] - 1, ly - 1, 3, 3, "y1" if k == 3 else "p2")
	var _m := marcas
	# embaixo: os 4 momentos no hangar (1x)
	var by := ay + ah + 3
	var bh := 360 - by - 4
	var hw := 155
	var hx0 := cx - 104
	for k in 4:
		var bx := ax + k * (hw + 4)
		blit_r(am, hang[k], Rect2i(hx0, feet_y + 10 - bh, hw, bh), bx, by)
		var et: String = ["HANGAR: GUARDA", "HANGAR: GOLPE", "HANGAR: ECO", "HANGAR: JANELA"][k]
		L.R(am, bx, by, L.text_w(et) + 6, 11, "ink")
		txt(am, et, bx + 3, by + 2, "y1")
		var nt: String = marcas[k]
		L.R(am, bx, by + bh - 11, L.text_w(nt) + 6, 11, "ink")
		txt(am, nt, bx + 3, by + bh - 9, "y1" if k == 3 else "cream")
	am.save_png(mock + "fase10e1_mestre_amostra.png")
	# 3x
	var tw3 := 0
	for k in 4:
		tw3 += (rs[k] as Rect2i).grow(5).size.x * 3 + 6
	var hh3 := 0
	for k in 4:
		hh3 = maxi(hh3, ((rs[k] as Rect2i).size.y + 10) * 3)
	var a3 := Image.create_empty(tw3 + 6, hh3 + 22, false, Image.FORMAT_RGBA8)
	a3.fill(L.col("d1"))
	xx = 6
	var topo := 9999
	for k in 4:
		topo = mini(topo, (rs[k] as Rect2i).position.y)
	for k in 4:
		var r3: Rect2i = (rs[k] as Rect2i).grow(5)
		r3.position.y = topo - 5
		r3.size.y = GY + 5 - r3.position.y
		blit(a3, cartao(fr[k], r3, 3), xx, 16)
		txt(a3, "3X - %s" % nomes[k], xx + 4, 4, "y1")
		xx += r3.size.x * 3 + 6
	a3.save_png(mock + "fase10e1_mestre_amostra_x3.png")
	if args.size() > 1:
		for k in 4:
			M.scaled(fr[k], 4).save_png(out + "dbg_a_%d.png" % k)
		for k in 3:
			M.scaled(cf[k], 4).save_png(out + "dbg_c_%d.png" % k)
	print("ok ", mock)
	quit()
