extends SceneTree
## Fase 10e2 (Artista de Personagens): AMOSTRA v2 do DONO DO TORNEIO, proposta A "O SOBRETUDO" (escolhida pelo dono),
## com o acabamento que o dono pediu ("muito mais bem feitos; arrume principalmente o chapéu, achei muito artificial").
## Biblioteca nova: tools/art/demonio10e2_v2_lib.gd. A v1 (tools/art/demonio10e2_lib.gd) fica intacta e é o "ANTES".
## Só mockup: NÃO registra nada no manifest e NÃO gera folha.
##
## Rodar headless de uma pasta temporária com project.godot vazio:
##   godot --headless --path <tmp> --script <repo>/tools/art/make_amostra_fase10e2_demonio_v2.gd -- <repo> [<saida>]
## Grava em <saida>/docs/arte/mockups/:
##   fase10e2_demonio_v2_antes_depois.png (caçador e demônio 3x, chapéu 6x, v1 x v2)
##   fase10e2_demonio_v2_amostra.png (1x, os 10 quadros), fase10e2_demonio_v2_amostra_x3.png (aviso do saque, troca,
##   aviso e agarrão da fase 2), fase10e2_demonio_v2_hangar_f1.png, fase10e2_demonio_v2_hangar_f2.png (640x360) e
##   fase10e2_demonio_v2_hangar_x3.png (recortes do ringue).

var L
var D
var D1
var R := ""

const CX := 360
const FEET := 318
const PIVO := 79
const MESA := Vector2i(546, 311)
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

func quadro_v1(P: Dictionary) -> Image:
	D1.build("A", P)
	return flipped(D1.render())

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
	D = load(R + "tools/art/demonio10e2_v2_lib.gd").new(L)
	D1 = load(R + "tools/art/demonio10e2_lib.gd").new(L)
	var player := Image.load_from_file(R + "assets/sprites/fight/fight_player_idle_disc.png").get_region(Rect2i(0, 0, 112, 104))
	var pb := bbox(player)

	# ------------------------------------------------------------------------------------------- ANTES x DEPOIS
	var a1 := quadro_v1(D1.p1_guarda())
	var a2 := quadro_v1(D1.p2_guarda())
	var b1 := quadro("A", D.p1_guarda())
	var b2 := quadro("A", D.p2_guarda())
	conferir_paleta([b1, b2], ["v2 F1", "v2 F2"])
	var ad := Image.create_empty(1300, 560, false, Image.FORMAT_RGBA8)
	ad.fill(L.col("d1"))
	txt(ad, "10E2 - A. O SOBRETUDO: ANTES (V1) X DEPOIS (V2). CAÇADOR E DEMÔNIO EM 3X, CHAPÉU EM 6X", 6, 4, "y1")
	var bb := bbox(a1).merge(bbox(b1)).merge(bbox(a2)).merge(bbox(b2)).grow(3)
	bb.size.y = D.GY + 3 - bb.position.y
	var x := 6
	var cards := [[a1, "ANTES - CAÇADOR"], [b1, "DEPOIS - CAÇADOR"], [a2, "ANTES - DEMÔNIO"], [b2, "DEPOIS - DEMÔNIO"]]
	for k in 4:
		var c := cartao(cards[k][0], bb, 3)
		blit(ad, c, x, 30)
		txt(ad, "3X " + cards[k][1], x + 2, 18, "g3" if k % 2 == 0 else "y1")
		x += c.get_width() + 6
	# chapéu 6x: recorte da cabeça da guarda
	var hr := Rect2i(D.W - 1 - 107, 28, 40, 30)
	var ha := cartao(a1, hr, 6)
	var hb := cartao(b1, hr, 6)
	var hy := 30 + cartao(a1, bb, 3).get_height() + 20
	if hy + ha.get_height() > ad.get_height():
		hy = 30
	var hx := x
	if hx + ha.get_width() > ad.get_width():
		hx = 6
	ad = ad.get_region(Rect2i(0, 0, x, 30 + cartao(a1, bb, 3).get_height() + 6))
	ad.save_png(mock + "fase10e2_demonio_v2_antes_depois.png")
	var ch := Image.create_empty(ha.get_width() * 2 + 18, ha.get_height() + 120, false, Image.FORMAT_RGBA8)
	ch.fill(L.col("d1"))
	blit(ch, ha, 6, 16)
	blit(ch, hb, 12 + ha.get_width(), 16)
	txt(ch, "6X ANTES: CAIXA SOBRE CAIXA", 8, 4, "g3")
	txt(ch, "6X DEPOIS: FELTRO DESENHADO À MÃO", 14 + ha.get_width(), 4, "y1")
	paragrafo(ch, "COPA COM O VINCO DO MEIO E 2 LÓBULOS, FITA DE COURO NA BASE, ABA COM ESPESSURA QUE SOBE NAS PONTAS E DESCE NA FRENTE, A PARTE DE BAIXO DA ABA À MOSTRA, SOMBRA DA ABA NA TESTA E NOS OLHOS, GASTO NA COPA E NA BORDA. LUZ DE CIMA E DA ESQUERDA (NO JOGO). NO DEMÔNIO, OS CHIFRES REPETEM ESSA ABA: CORREM NA HORIZONTAL E A PONTA SOBE.", 8, ha.get_height() + 24, ch.get_width() - 16, "cream")
	ch.save_png(mock + "fase10e2_demonio_v2_chapeu_x6.png")

	# ------------------------------------------------------------------------------------------- AMOSTRA v2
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
		rs.append(bbox(f).merge(sb))
		alt.append(D.GY - sb.position.y + 1)
	conferir_paleta(fr, nm)
	print("alturas: ", alt)
	var am := Image.create_empty(640, 360, false, Image.FORMAT_RGBA8)
	am.fill(L.col("d1"))
	txt(am, "10E2 - AMOSTRA V2: A. O SOBRETUDO (1X, TAMANHO REAL, VIRADO PARA A ESQUERDA COMO NO JOGO)", 6, 4, "y1")
	var faixas := [[0, 5, "FASE 1: O SAQUE  |  TROCA DE FASE (ATÉ 3 S)"], [5, 10, "TROCA  |  FASE 2: A ALMA"]]
	var ay := 14
	for fi in 2:
		var i0: int = faixas[fi][0]
		var i1: int = faixas[fi][1]
		var ah := 158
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
		var xx := 8 + gap
		if fi == 0:
			blit_r(am, player, pb, xx, chao - (98 - pb.position.y))
			txt(am, "LUTADOR", xx + pb.size.x / 2 - L.text_w("LUTADOR") / 2, chao + 3, "g3")
			xx += pb.size.x + gap
		for k in range(i0, i1):
			var r2: Rect2i = rs[k]
			blit_r(am, fr[k], r2, xx, chao - (D.GY - r2.position.y))
			var et: String = rot[k]
			var lw: int = L.text_w(et)
			txt(am, et, maxi(6, mini(632 - lw, xx + r2.size.x / 2 - lw / 2)), chao + 3, "r3" if k in [3, 4, 5] else "y1")
			xx += r2.size.x + gap
		ay += ah + 4
	paragrafo(am, "MESMA IDEIA DA V1; MUDOU O DESENHO: CHAPÉU À MÃO, SOBRETUDO COM PESO E DOBRAS, ROSTO PARA 1X, DEDOS, DEMÔNIO COM CABEÇA E OMBROS FORTES, ASAS COM VARETAS E RECORTE DE BRASA.", 8, ay + 2, 624, "cream")
	am.save_png(mock + "fase10e2_demonio_v2_amostra.png")
	# 3x: aviso do saque, troca (cai, brasa, levanta), aviso e agarrão da fase 2
	var ids := [[1, 3, 4, 5], [7, 8, 9]]
	var linhas := []
	var wmax := 0
	var htot := 0
	for g in ids:
		var w3 := 6
		for k in g:
			w3 += (rs[k] as Rect2i).grow(5).size.x * 3 + 6
		wmax = maxi(wmax, w3)
		htot += D.H * 3 + 20
	var a3 := Image.create_empty(wmax, htot, false, Image.FORMAT_RGBA8)
	a3.fill(L.col("d1"))
	var y3 := 0
	for g in ids:
		var x3 := 6
		for k in g:
			var r3: Rect2i = (rs[k] as Rect2i).grow(5)
			r3.position.y = 0
			r3.size.y = D.H
			blit(a3, cartao(fr[k], r3, 3), x3, y3 + 14)
			txt(a3, "3X - %s (%d PX)" % [nm[k], alt[k]], x3 + 3, y3 + 4, "y1")
			x3 += r3.size.x * 3 + 6
		y3 += D.H * 3 + 20
	a3.save_png(mock + "fase10e2_demonio_v2_amostra_x3.png")

	# ------------------------------------------------------------------------------------------- HANGAR
	var h1 := hangar_base(0)
	no_hangar(h1, fr[1])
	h1.save_png(mock + "fase10e2_demonio_v2_hangar_f1.png")
	var ht := hangar_base(1)
	no_hangar(ht, fr[4])
	var h2 := hangar_base(1)
	no_hangar(h2, fr[8])
	fio_alma(h2, PEITO_LUTADOR, Vector2i(PEITO_LUTADOR.x + 16, PEITO_LUTADOR.y - 1))
	h2.save_png(mock + "fase10e2_demonio_v2_hangar_f2.png")
	var h3 := hangar_base(1)
	no_hangar(h3, fr[7])
	var rc := Rect2i(232, 168, 176, 158)
	var hs := [h1, ht, h3, h2]
	var rcs := [rc, Rect2i(262, 168, 176, 158), rc, rc]
	var hn := ["FASE 1: AVISO DO SAQUE (MÃO NO COLDRE VAZIO)", "TROCA: CAÍDO, BRASA NAS COSTURAS, PISTOLA DERRETE",
		"FASE 2: AVISO, A MÃO EM BRASA ABRE", "FASE 2: AGARRÃO, A ALMA DOURADA NA HORIZONTAL"]
	var hz := Image.create_empty(rc.size.x * 6 + 6, rc.size.y * 6 + 34, false, Image.FORMAT_RGBA8)
	hz.fill(L.col("d1"))
	for k in 4:
		var cz := scaled((hs[k] as Image).get_region(rcs[k]), 3)
		var px := (k % 2) * (rc.size.x * 3 + 6)
		var py := (k / 2) * (rc.size.y * 3 + 14) + 14
		blit(hz, cz, px, py)
		txt(hz, "3X " + hn[k], px + 4, py - 11, "y1")
	hz.save_png(mock + "fase10e2_demonio_v2_hangar_x3.png")
	print("ok ", mock)
	quit()
