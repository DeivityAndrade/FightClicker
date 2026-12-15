extends SceneTree
## Fase 10e2 (Artista de Personagens): CONCEITO do DONO DO TORNEIO (3 propostas, cada uma com as 2 formas) + AMOSTRA da
## recomendada (A, O SOBRETUDO): fase 1 (guarda, aviso do SAQUE = mão no coldre vazio, SAQUE = soco do quadril), troca de
## fase (cai de costas e o chapéu rola; brasa nas costuras; levanta demônio), fase 2 (guarda, aviso = mão em brasa abre,
## agarrão que puxa a alma dourada, 1 s parado de olhos fechados). Amostra no hangar, pistola na mesa da juíza
## (inteira e derretendo) e prancha lado a lado com a referência de clima do dono (prova de que não copiou).
## Só mockup: NÃO registra nada no manifest e NÃO gera folha.
## Escopo: docs/fases/fase10e-escopo.md §3.2, §3.3, §7 (riscos John, referência, Visitante), E8 e E9.
## Biblioteca: tools/art/demonio10e2_lib.gd (motor do urso v2 / PRENSA, paleta de 45 cores, sem modulate).
##
## Rodar headless de uma pasta temporária com project.godot vazio:
##   godot --headless --path <tmp> --script <repo>/tools/art/make_conceito_fase10e2_demonio.gd -- <repo> [<saida>]
## Lê: docs/arte/mockups/fase10d_arena_b_hangar_sem_urso.png (arena aprovada, com o lutador),
##     assets/sprites/fight/fight_player_idle_disc.png (escala), docs/arte/referencias/dono_torneio_clima_NAO_COPIAR.jpg.
## Grava em <saida>/docs/arte/mockups/fase10e2_demonio_*.png.

var L
var D
var R := ""

const CX := 360        # pé do adversário no hangar (contrato das arenas, como o urso e a PRENSA)
const FEET := 318
const PIVO := 79       # pivô no desenho (virado para a direita), entre os pés da guarda
const MESA := Vector2i(546, 311)   # canto da pistola em cima da mesa do córner (a mesa da juíza)
const PEITO_LUTADOR := Vector2i(293, 265)

func flipped(im: Image) -> Image:
	var c: Image = im.duplicate()
	c.flip_x()
	return c

func scaled(im: Image, k: int) -> Image:
	var b: Image = im.duplicate()
	b.resize(im.get_width() * k, im.get_height() * k, Image.INTERPOLATE_NEAREST)
	return b

func bbox(im: Image) -> Rect2i:
	var x0 := 9999
	var y0 := 9999
	var x1 := -1
	var y1 := -1
	for y in im.get_height():
		for x in im.get_width():
			if im.get_pixel(x, y).a > 0.0:
				x0 = mini(x0, x); y0 = mini(y0, y); x1 = maxi(x1, x); y1 = maxi(y1, y)
	return Rect2i(x0, y0, x1 - x0 + 1, y1 - y0 + 1)

func blit(dst: Image, src: Image, x: int, y: int) -> void:
	dst.blend_rect(src, Rect2i(Vector2i.ZERO, src.get_size()), Vector2i(x, y))

func blit_r(dst: Image, src: Image, r: Rect2i, x: int, y: int) -> void:
	dst.blend_rect(src, r, Vector2i(x, y))

func txt(im: Image, s: String, x: int, y: int, c := "cream") -> void:
	L.text(im, s, x, y, c, 1, "ink")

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

func paragrafo(im: Image, s: String, x: int, y: int, w: int, c := "cream") -> int:
	var j := 0
	for ln in quebra(s, w):
		txt(im, ln, x, y + j * 10, c)
		j += 1
	return y + j * 10

## cartão de fundo liso com chão
func cartao(fr: Image, r: Rect2i, k: int, fundo := "b0") -> Image:
	var card := Image.create_empty(r.size.x, r.size.y, false, Image.FORMAT_RGBA8)
	card.fill(L.col(fundo))
	var gy: int = D.GY + 1 - r.position.y
	if gy < r.size.y:
		L.R(card, 0, gy, r.size.x, r.size.y - gy, "d1")
	blit_r(card, fr, r, 0, 0)
	return scaled(card, k)

func quadro(st: String, P: Dictionary) -> Image:
	D.build(st, P)
	return flipped(D.render())

func silh(st: String, P: Dictionary) -> Image:
	D.build(st, P)
	return flipped(D.silhueta())

func conferir_paleta(fr: Array, nomes: Array) -> void:
	var pal := {}
	for kk in L.PAL_HEX:
		pal[L.PAL_HEX[kk]] = true
	var ruins := 0
	for k in fr.size():
		var im0: Image = fr[k]
		for y in im0.get_height():
			for x in im0.get_width():
				var c := im0.get_pixel(x, y)
				if c.a > 0.0 and not pal.has(c.to_html(false)):
					ruins += 1
					if ruins < 3:
						print("AVISO cor fora da paleta em ", nomes[k], " ", x, ",", y)
	print("paleta: %d quadros conferidos, %d pixels fora" % [fr.size(), ruins])

## põe o quadro (já espelhado) no hangar com o pivô em (cx, FEET)
func no_hangar(h: Image, fr: Image, cx := CX) -> void:
	blit(h, fr, cx - (D.W - 1 - PIVO), FEET - D.GY)

func hangar_base(pistola_estado: int) -> Image:
	var h := Image.load_from_file(R + "docs/arte/mockups/fase10d_arena_b_hangar_sem_urso.png")
	h.convert(Image.FORMAT_RGBA8)
	if pistola_estado >= 0:
		blit(h, D.pistola(pistola_estado), MESA.x, MESA.y)
		if pistola_estado == 1:
			# poça de brasa na mesa e calor parado em cima (sem fumaça voando)
			for x in range(MESA.x + 1, MESA.x + 12):
				if (x % 3) != 0:
					h.set_pixel(x, MESA.y + 8, L.col("r1"))
			h.set_pixel(MESA.x + 5, MESA.y - 2, L.col("r2"))
			h.set_pixel(MESA.x + 8, MESA.y - 3, L.col("y0"))
	return h

## a alma saindo do peito do lutador: fio dourado HORIZONTAL e curto até a mão do demônio (nunca de cima)
func fio_alma(h: Image, a: Vector2i, b: Vector2i) -> void:
	for x in range(a.x, b.x + 1):
		var t := float(x - a.x) / maxf(b.x - a.x, 1)
		var y := int(round(lerpf(a.y, b.y, t) + sin(t * TAU * 1.5) * 1.0))
		h.set_pixel(x, y, L.col("y2" if t > 0.15 else "white"))
		h.set_pixel(x, y + 1, L.col("y1"))
		if (x % 2) == 0:
			h.set_pixel(x, y - 1, L.col("y0"))
	# o ponto de onde sai, no peito
	for o in [Vector2i(0, 0), Vector2i(-1, 0), Vector2i(0, -1), Vector2i(0, 1), Vector2i(-1, 1)]:
		h.set_pixel(a.x + o.x, a.y + o.y, L.col("y2"))
	for o in [Vector2i(-2, 0), Vector2i(-1, -1), Vector2i(-1, 2), Vector2i(-2, 1)]:
		h.set_pixel(a.x + o.x, a.y + o.y, L.col("y0"))

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	R = args[0].replace("\\", "/").trim_suffix("/") + "/"
	var out := R
	if args.size() > 1:
		out = args[1].replace("\\", "/").trim_suffix("/") + "/"
	var mock := out + "docs/arte/mockups/"
	DirAccess.make_dir_recursive_absolute(mock)
	L = load(R + "tools/art/pixel_lib.gd").new()
	D = load(R + "tools/art/demonio10e2_lib.gd").new(L)
	var player := Image.load_from_file(R + "assets/sprites/fight/fight_player_idle_disc.png").get_region(Rect2i(0, 0, 112, 104))
	var pb := bbox(player)
	var p_alt := 98 - pb.position.y + 1

	# ------------------------------------------------------------------------------------------- CONCEITO
	var est := ["A", "B", "C"]
	var titulos := ["A. O SOBRETUDO", "B. O PELEGO", "C. O CARVOEIRO"]
	var textos := [
		"CAÇADOR ALTO E MAGRO: ABA LARGA E RETA, SOBRETUDO DE POEIRA, COLDRE VAZIO, RELICÁRIO NA FIVELA, ESPORA. DEMÔNIO: A ABA VIRA CHIFRES, O SOBRETUDO VIRA COURO DELE, AS COSTURAS VIRAM BRASA. CINTO, COLDRE E RELICÁRIO FICAM: É ELE.",
		"CAÇADOR DE PELES PARRUDO: CASACO DE BISÃO, GORRO DE PELO, BARBA. DEMÔNIO: JUBA, CORCOVA, CHIFRES DE TOURO. PELO E MASSA LEMBRAM O URSO; O GORRO TIRA O VELHO OESTE.",
		"CAÇADOR SECO DE COLETE E CHAPÉU-COCO. DEMÔNIO: CARVÃO RACHADO COM BRASA, CHIFRES CURTOS. VIRA \"MONSTRO DE LAVA\" GENÉRICO E A ROCHA COM BRILHO NAS JUNTAS LEMBRA A PRENSA.",
	]
	var g1 := []
	var g2 := []
	var nomes := []
	for k in 3:
		g1.append(quadro(est[k], D.p1_guarda()))
		g2.append(quadro(est[k], D.p2_guarda()))
		nomes.append(titulos[k] + " F1")
		nomes.append(titulos[k] + " F2")
	conferir_paleta(g1 + g2, nomes)
	var im := Image.create_empty(640, 360, false, Image.FORMAT_RGBA8)
	im.fill(L.col("d1"))
	txt(im, "10E2 - O DONO DO TORNEIO: 3 PROPOSTAS (FASE 1 CAÇADOR, FASE 2 DEMÔNIO), 1X E ROSTO 2X", 6, 4, "y1")
	var colw := 210
	for k in 3:
		var x0 := 4 + k * (colw + 2)
		L.R(im, x0, 14, colw, 342, "b0")
		txt(im, titulos[k], x0 + 4, 17, "y1")
		if k == 0:
			var rw: int = L.text_w("RECOMENDADO")
			L.R(im, x0 + colw - rw - 10, 15, rw + 6, 10, "gr1")
			txt(im, "RECOMENDADO", x0 + colw - rw - 7, 16, "white")
		# as 2 formas lado a lado, 1x, no mesmo chão
		var b1 := bbox(g1[k])
		var b2 := bbox(g2[k])
		var topo := mini(b1.position.y, b2.position.y)
		var ch: int = 28 + (D.GY + 1 - topo) + 4
		L.R(im, x0 + 2, 28, colw - 4, ch - 28, "b0")
		L.R(im, x0 + 2, ch - 3, colw - 4, 3, "d1")
		var esp := (colw - 4 - b1.size.x - b2.size.x) / 3
		var fx1 := x0 + 2 + esp
		blit_r(im, g1[k], b1, fx1, ch - 3 - (D.GY + 1 - b1.position.y))
		var fx2 := fx1 + b1.size.x + esp
		blit_r(im, g2[k], b2, fx2, ch - 3 - (D.GY + 1 - b2.position.y))
		txt(im, "FASE 1", fx1 + b1.size.x / 2 - L.text_w("FASE 1") / 2, ch + 1, "g3")
		txt(im, "FASE 2", fx2 + b2.size.x / 2 - L.text_w("FASE 2") / 2, ch + 1, "r3")
		# rostos 3x: a mesma pessoa (o olho em brasa já está na fase 1)
		var ry: int = ch + 12
		var hr1 := Rect2i(D.W - 1 - 99, 32, 26, 27)
		var hr2 := Rect2i(D.W - 1 - 103, 12, 36, 34)
		var c1 := cartao(g1[k], hr1, 2)
		var c2 := cartao(g2[k], hr2, 2)
		blit(im, c1, x0 + 8, ry)
		blit(im, c2, x0 + 8 + c1.get_width() + 6, ry)
		var tx := x0 + 8 + c1.get_width() + c2.get_width() + 12
		paragrafo(im, "ROSTO 2X: O OLHO DE BRASA JÁ NA FASE 1", tx, ry + 2, x0 + colw - 4 - tx, "g3")
		paragrafo(im, textos[k], x0 + 4, ry + c2.get_height() + 4, colw - 8)
	im.save_png(mock + "fase10e2_demonio_conceito.png")
	# 3x: fase 1 em cima, fase 2 embaixo
	var cards := []
	var tw := 6
	var th1 := 0
	var th2 := 0
	for k in 3:
		var bb: Rect2i = bbox(g1[k]).merge(bbox(g2[k])).grow(4)
		bb.size.y = D.GY + 3 - bb.position.y
		var a1 := cartao(g1[k], bb, 3)
		var a2 := cartao(g2[k], bb, 3)
		cards.append([a1, a2])
		tw += a1.get_width() + 6
		th1 = maxi(th1, a1.get_height())
	var f3 := Image.create_empty(tw, th1 * 2 + 40, false, Image.FORMAT_RGBA8)
	f3.fill(L.col("d1"))
	var xx := 6
	for k in 3:
		var a1: Image = cards[k][0]
		var a2: Image = cards[k][1]
		txt(f3, "3X " + titulos[k] + " - FASE 1 / FASE 2", xx + 2, 5, "y1")
		blit(f3, a1, xx, 16 + th1 - a1.get_height())
		blit(f3, a2, xx, 20 + th1 + th1 - a2.get_height())
		xx += a1.get_width() + 6
	f3.save_png(mock + "fase10e2_demonio_conceito_x3.png")

	# ------------------------------------------------------------------------------------------- AMOSTRA (A)
	# alvo da mão no agarrão: a alma fica a ~20 px do peito do lutador, na mesma altura (horizontal e curta)
	var ox: int = (CX - (D.W - 1 - PIVO)) + D.W - 1 - (PEITO_LUTADOR.x + 21)
	var alvo := Vector2(float(ox) - 9.0, float(PEITO_LUTADOR.y - (FEET - D.GY)) - 3.0)
	var poses := [D.p1_guarda(), D.p1_aviso(), D.p1_saque(), D.t1_caido(false), D.t1_caido(true),
		D.t3_levanta(), D.p2_guarda(), D.p2_aviso(), D.p2_agarra(alvo), D.p2_engoliu()]
	var rot := ["GUARDA", "AVISO", "SAQUE", "0 S: CAI", "0,5 S: BRASA",
		"1,5 S: LEVANTA", "2,5 S: GUARDA", "AVISO", "AGARRÃO", "1 S PARADO"]
	var fr := []
	var nm := []
	var rs := []
	var alt := []
	for P in poses:
		var f := quadro("A", P)
		fr.append(f)
		nm.append(P.nome)
		var sb := bbox(silh("A", P))
		var bf := bbox(f).merge(sb)
		rs.append(bf)
		alt.append(D.GY - sb.position.y + 1)
	conferir_paleta(fr, nm)
	print("alturas: ", alt)
	var am := Image.create_empty(640, 360, false, Image.FORMAT_RGBA8)
	am.fill(L.col("d1"))
	txt(am, "10E2 - AMOSTRA: A. O SOBRETUDO (1X, TAMANHO REAL, VIRADO PARA A ESQUERDA COMO NO JOGO)", 6, 4, "y1")
	var faixas := [[0, 5, "FASE 1: O SAQUE  |  TROCA DE FASE (ATÉ 3 S)"], [5, 10, "TROCA  |  FASE 2: A ALMA"]]
	var ay := 14
	for fi in 2:
		var i0: int = faixas[fi][0]
		var i1: int = faixas[fi][1]
		var ah := 150
		var chao := ay + ah - 14
		L.R(am, 4, ay, 632, ah, "b0")
		L.R(am, 4, chao + 1, 632, ay + ah - chao - 1, "d1")
		txt(am, faixas[fi][2], 8, ay + 3, "y1")
		var larg := 0
		for k in range(i0, i1):
			larg += (rs[k] as Rect2i).size.x
		if fi == 0:
			larg += pb.size.x
		var n := (i1 - i0) + (1 if fi == 0 else 0)
		var gap := (624 - larg) / (n + 1)
		var x := 8 + gap
		if fi == 0:
			blit_r(am, player, pb, x, chao - (98 - pb.position.y))
			var pl := "LUTADOR"
			txt(am, pl, x + pb.size.x / 2 - L.text_w(pl) / 2, chao + 3, "g3")
			x += pb.size.x + gap
		for k in range(i0, i1):
			var r2: Rect2i = rs[k]
			blit_r(am, fr[k], r2, x, chao - (D.GY - r2.position.y))
			var et: String = rot[k]
			var cor := "y1"
			if k in [3, 4, 5]:
				cor = "r3"
			var lw: int = L.text_w(et)
			txt(am, et, maxi(6, mini(632 - lw, x + r2.size.x / 2 - lw / 2)), chao + 3, cor)
			x += r2.size.x + gap
		ay += ah + 4
	# notas
	var ny := ay + 2
	paragrafo(am, "AVISO DO SAQUE: BASE LARGA, ABA TAPA OS OLHOS, MÃO ABERTA SOBRE O COLDRE VAZIO, ESPORA TILINTA. AVISO DA ALMA: A MÃO EM BRASA ABRE COM HALO. A ALMA É DOURADA E QUENTE, NA HORIZONTAL; A SOMBRA DO MESTRE É LILÁS E FRIA.", 8, ny, 520, "cream")
	# amostra de cores alma x sombra
	var sx := 540
	L.R(am, sx, ny, 92, 30, "b0")
	for k in 4:
		L.R(am, sx + 4 + k * 10, ny + 4, 9, 9, ["white", "y2", "y1", "y0"][k])
		L.R(am, sx + 4 + k * 10, ny + 17, 9, 9, ["p2", "p1", "p0", "ink"][k])
	txt(am, "ALMA", sx + 48, ny + 5, "y1")
	txt(am, "SOMBRA", sx + 48, ny + 18, "p2")
	am.save_png(mock + "fase10e2_demonio_amostra.png")
	# 3x em três pranchas
	var grupos := [["fase1", [0, 1, 2]], ["troca", [3, 4, 5, 6]], ["fase2", [7, 8, 9]]]
	for g in grupos:
		var ids: Array = g[1]
		var w3 := 6
		for k in ids:
			w3 += (rs[k] as Rect2i).grow(5).size.x * 3 + 6
		var a3 := Image.create_empty(w3, D.H * 3 + 20, false, Image.FORMAT_RGBA8)
		a3.fill(L.col("d1"))
		var x3 := 6
		for k in ids:
			var r3: Rect2i = (rs[k] as Rect2i).grow(5)
			r3.position.y = 0
			r3.size.y = D.H
			blit(a3, cartao(fr[k], r3, 3), x3, 14)
			txt(a3, "3X - %s (%d PX)" % [nm[k], alt[k]], x3 + 3, 4, "y1")
			x3 += r3.size.x * 3 + 6
		a3.save_png(mock + "fase10e2_demonio_amostra_%s_x3.png" % g[0])

	# ------------------------------------------------------------------------------------------- HANGAR
	# fase 1: aviso do SAQUE, pistola inteira na mesa da juíza
	var h1 := hangar_base(0)
	no_hangar(h1, fr[1])
	h1.save_png(mock + "fase10e2_demonio_hangar_f1.png")
	# troca: caído, brasa nas costuras, pistola derretendo
	var ht := hangar_base(1)
	no_hangar(ht, fr[4])
	ht.save_png(mock + "fase10e2_demonio_hangar_troca.png")
	# fase 2: o agarrão puxando a alma (fio dourado horizontal do peito à mão)
	var h2 := hangar_base(1)
	no_hangar(h2, fr[8])
	var orb_x := PEITO_LUTADOR.x + 21
	fio_alma(h2, PEITO_LUTADOR, Vector2i(orb_x - 5, PEITO_LUTADOR.y - 1))
	h2.save_png(mock + "fase10e2_demonio_hangar_f2.png")
	# 3x: recortes do ringue, 2x2 (aviso, troca, agarrão, engoliu)
	var h4 := hangar_base(1)
	no_hangar(h4, fr[9])
	var rc := Rect2i(232, 176, 168, 150)
	var hz := Image.create_empty(rc.size.x * 2 * 3 + 6, rc.size.y * 2 * 3 + 6 + 28, false, Image.FORMAT_RGBA8)
	hz.fill(L.col("d1"))
	var hs := [h1, ht, h2, h4]
	var hn := ["FASE 1: AVISO DO SAQUE (MÃO NO COLDRE VAZIO)", "TROCA: CAÍDO, BRASA NAS COSTURAS (PISTOLA DERRETE NA MESA)",
		"FASE 2: AGARRÃO, A ALMA DOURADA SAI NA HORIZONTAL", "FASE 2: ENGOLIU, 1 S PARADO DE OLHOS FECHADOS (JANELA)"]
	for k in 4:
		var rr := rc
		if k == 1:
			rr = Rect2i(262, 176, 168, 150)
		var cz := scaled((hs[k] as Image).get_region(rr), 3)
		var px := (k % 2) * (rc.size.x * 3 + 6)
		var py := (k / 2) * (rc.size.y * 3 + 6 + 14) + 14
		blit(hz, cz, px, py)
		txt(hz, "3X " + hn[k], px + 4, py - 11, "y1")
	hz.save_png(mock + "fase10e2_demonio_hangar_x3.png")
	# pistola na mesa em 4x (inteira e derretendo)
	var pz := Image.create_empty(2 * 60 * 4 + 12, 40 * 4 + 16, false, Image.FORMAT_RGBA8)
	pz.fill(L.col("d1"))
	for k in 2:
		var hb := hangar_base(k)
		blit(pz, scaled(hb.get_region(Rect2i(MESA.x - 22, MESA.y - 12, 60, 40)), 4), 4 + k * (60 * 4 + 4), 14)
		txt(pz, ["4X PISTOLA NA MESA (METAL ESCURO, LISA)", "4X DERRETE NA TROCA DE FASE"][k], 6 + k * (60 * 4 + 4), 3, "y1")
	pz.save_png(mock + "fase10e2_demonio_pistola_x4.png")

	# ------------------------------------------------------------------------------------------- REFERÊNCIA x NOSSO
	var ref := Image.load_from_file(R + "docs/arte/referencias/dono_torneio_clima_NAO_COPIAR.jpg")
	ref.convert(Image.FORMAT_RGBA8)
	ref.resize(230, 230, Image.INTERPOLATE_BILINEAR)
	var pr := Image.create_empty(820, 420, false, Image.FORMAT_RGBA8)
	pr.fill(L.col("d1"))
	txt(pr, "10E2 - REFERÊNCIA DO DONO (SÓ CLIMA) X O NOSSO (A. O SOBRETUDO): O QUE NÃO VEIO DELA", 6, 4, "y1")
	blit(pr, ref, 6, 16)
	txt(pr, "REFERÊNCIA DO DONO (NÃO COPIAR)", 8, 249, "g3")
	var bq1 := bbox(fr[0]).grow(3)
	bq1.size.y = D.GY + 3 - bq1.position.y
	var bq2 := bbox(fr[6]).grow(3)
	bq2.size.y = D.GY + 3 - bq2.position.y
	var q1 := cartao(fr[0], bq1, 2)
	var q2 := cartao(fr[6], bq2, 2)
	var qy := 16 + q2.get_height() - q1.get_height()
	blit(pr, q1, 242, qy)
	blit(pr, q2, 242 + q1.get_width() + 4, 16)
	txt(pr, "NOSSO FASE 1, 2X", 244, qy + 2, "y1")
	txt(pr, "NOSSO FASE 2, 2X", 246 + q1.get_width() + 4, 18, "y1")
	var lx := 242 + q1.get_width() + q2.get_width() + 14
	var itens := [
		"CHAPÉU: ABA RETA E LARGA, COPA BAIXA (LÁ: ABA CURVADA COM RECORTE).",
		"GOLA: LENÇO SOLTO, SEM GOLA ALTA.",
		"ROSTO: MAGRO E GRISALHO, SÓ BARBA POR FAZER (LÁ: CAVANHAQUE E BIGODE).",
		"ARMA: NENHUMA NO CORPO, COLDRE VAZIO. A PISTOLA É ESCURA E LISA E FICA NA MESA (LÁ: CLARA, TRABALHADA, NA MÃO).",
		"BRAÇO: O CORPO INTEIRO VIRA DEMÔNIO; NADA DE ESPINHOS DE UM LADO SÓ.",
		"OMBRO: SEM OMBREIRA DE PLACAS; O SOBRETUDO VIRA ABAS DE COURO DELE.",
		"VEIO SÓ O CLIMA: COURO ESCURO, BRASA, LUZ QUENTE.",
		"SEM JOHN: NADA DE BALA, MIRA, TIRO OU \"FECHO E DOIS TOQUES\".",
		"SEM VISITANTE: NADA ESTICA, SEM VERDE, A ALMA VAI NA HORIZONTAL.",
	]
	var iy := 18
	for it in itens:
		iy = paragrafo(pr, "- " + it, lx, iy, 814 - lx, "cream") + 4
	var sil1 := silh("A", D.p1_guarda())
	var sil2 := silh("A", D.p2_guarda())
	var sy := 262
	L.R(pr, 6, sy, 230, 152, "cream")
	var s1 := bbox(sil1)
	var s2 := bbox(sil2)
	blit_r(pr, sil1, s1, 30, sy + 148 - s1.size.y)
	blit_r(pr, sil2, s2, 120, sy + 148 - s2.size.y)
	var ty := maxi(iy + 6, 16 + q2.get_height() + 8)
	txt(pr, "SILHUETAS 1X (À ESQUERDA)", 242, ty, "g3")
	paragrafo(pr, "FASE 1: A ABA LARGA E RETA E O SOBRETUDO ABERTO PARA TRÁS. FASE 2: O MESMO HOMEM, MAIOR; OS CHIFRES NO LUGAR DA ABA E AS ABAS DE COURO SUBINDO ACIMA DO OMBRO.", 242, ty + 12, 570, "cream")
	pr.save_png(mock + "fase10e2_demonio_referencia.png")
	if args.size() > 1:
		pass
	print("ok ", mock)
	quit()
