extends SceneTree
## Fase 10d2 (Diretor de Arte): os troféus do ciborgue A PRENSA (id do design cib_bolt / cib_bolt_rare).
## Mesmo padrão e acabamento dos troféus do urso (tools/art/make_arte_fase10d1_pecas.gd, trofeu()):
## pedestal de madeira com plaquinha, peça dourada deitada em diagonal sobre pinos de latão, contorno ink de 1 px,
## luz de cima/esquerda; o raro ganha assinatura, halo pontilhado, brilhinhos e plaquinha dourada.
##
## Grava (1x, paleta de 45, sem alfa parcial, sem modulate; mesmo tamanho do placeholder, o manifest não muda):
##   assets/sprites/chave_mundial/trophy_cib.png        44x30, pivô (22,29): PARAFUSO DA PRENSA DOURADO
##   assets/sprites/chave_mundial/trophy_cib_rare.png   44x30, pivô (22,29): PARAFUSO ASSINADO (o raro)
##   docs/arte/mockups/fase10d2_trofeus.png             prancha: os dois em 1x e 3x, ao lado dos troféus do urso
##
## O parafuso: cabeça sextavada (3 faces à vista), arruela, corpo com rosca, a porca apertada perto da ponta e a ponta
## ROMPIDA (o aço cru aparece no corte: ele saiu da prensa no tranco, como a perna saiu do banco).
## O raro: o "13" puncionado na cabeça (o Inscrito Nº 13 assina como operário: número batido no metal) e, a mais,
## a faixa de aviso preta e amarela da prensa pintada no corpo, logo depois da arruela.
##
## Rodar headless de uma pasta temporária com project.godot vazio:
##   godot --headless --path <tmp> --script <repo>/tools/art/make_arte_fase10d2_trofeus.gd -- <repo>

const OUT := "assets/sprites/chave_mundial/"
const GOLD := ["br2", "br3", "y0", "y1", "y2"]   # escuro -> brilho (a mesma rampa da perna do urso)

var L
var R := ""


func blit(dst: Image, src: Image, x: int, y: int) -> void:
	dst.blend_rect(src, Rect2i(Vector2i.ZERO, src.get_size()), Vector2i(x, y))

func bayer(x: int, y: int) -> float:
	return (float(L.BAYER[y & 3][x & 3]) + 0.5) / 16.0 - 0.5

func P(im: Image, x: int, y: int, c: String) -> void:
	if x >= 0 and y >= 0 and x < im.get_width() and y < im.get_height():
		im.set_pixel(x, y, L.col(c))

func cn(c: Color) -> String:
	var hx := c.to_html(false)
	for k in L.PAL_HEX:
		if L.PAL_HEX[k] == hx:
			return k
	return ""

func contorno(im: Image, c := "ink") -> void:
	var w := im.get_width()
	var h := im.get_height()
	var marca := []
	for y in h:
		for x in w:
			if im.get_pixel(x, y).a > 0.0:
				continue
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var q: Vector2i = Vector2i(x, y) + d
				if q.x >= 0 and q.y >= 0 and q.x < w and q.y < h and im.get_pixel(q.x, q.y).a > 0.0:
					marca.append(Vector2i(x, y))
					break
	for p in marca:
		im.set_pixelv(p, L.col(c))

func paleta_ok(im: Image, nome: String) -> int:
	var ruins := 0
	for y in im.get_height():
		for x in im.get_width():
			var c := im.get_pixel(x, y)
			if c.a == 0.0:
				continue
			if c.a < 1.0 or cn(c) == "" or cn(c) in ["f0", "f1", "f2"]:
				ruins += 1
	if ruins > 0:
		print("ERRO paleta/alfa em ", nome, ": ", ruins, " px")
	return ruins

# ================================================================================================ o parafuso
## O parafuso é montado em PEÇAS, cada uma na sua camada com a linha de separação br0 (a cabeça e a porca por cima do
## corpo, a arruela entre a cabeça e o corpo); no fim, o contorno ink de 1 px em volta do conjunto.
## Medidas ao longo do eixo, em px a partir da ponta da cabeça.
const HEAD := 7.0      # cabeça sextavada: 0..HEAD
const ARR := 9.6       # arruela: HEAD..ARR
const NUT0 := 21.5     # porca: NUT0..NUT1
const NUT1 := 26.5
const LEN := 35.5      # ponta rompida no fim
const HW_HEAD := 6.6
const HW_ARR := 8.0
const HW_BODY := 3.4
const HW_NUT := 5.9

var _a := Vector2(6.0, 7.0)      # ponta da cabeça (em cima, à esquerda)
var _b := Vector2(41.0, 17.5)    # ponta rompida (embaixo, à direita)

## Prisma sextavado visto de lado: 3 faces à vista (de cima = clara, do meio, de baixo = escura), arestas de 1 px.
## sl = s com o sinal da luz (positivo = lado de cima/esquerda); hw = meia-largura.
func face_hex(sl: float, hw: float, t: float, t0: float, t1: float) -> String:
	var e := hw * 0.36
	var c := ""
	if absf(sl - e) < 0.55:
		c = GOLD[4]   # a aresta de cima pega a luz
	elif absf(sl + e) < 0.55:
		c = GOLD[0]
	elif sl > e:
		c = GOLD[3]
		if sl > hw - 1.2:
			c = GOLD[2]   # a face de cima vira para trás: um tom abaixo na borda
	elif sl > -e:
		c = GOLD[2]
	else:
		c = GOLD[1]
	# chanfro nas duas pontas do prisma: um tom acima (pega luz) na de cima, um abaixo na de baixo
	if t - t0 < 0.9 or t1 - t < 0.9:
		if c == GOLD[3]:
			c = GOLD[4]
		elif c == GOLD[2]:
			c = GOLD[3]
		elif c == GOLD[1]:
			c = GOLD[2]
	return c

## Corpo com rosca: 3 faixas de luz pelo cilindro e o sulco do filete inclinado a cada 2,5 px.
func rosca(sl: float, hw: float, t: float, s: float) -> String:
	var k := sl / hw
	var i := 2
	if k > 0.62:
		i = 4
	elif k > 0.05:
		i = 3
	elif k < -0.62:
		i = 1
	var f := fmod(t + s * 0.40 + 50.0, 2.5)
	if f < 0.95:
		i -= 2 if k > 0.05 else 1
	if i < 0:
		return "br1"
	return GOLD[i]

func parte(rare: bool, tipo: String, t0: float, t1: float, hw: float) -> Image:
	var lay: Image = L.blank(44, 30)
	var d := _b - _a
	var u := d / d.length()
	var n := Vector2(-u.y, u.x)
	var luz := Vector2(-0.6, -0.8)
	var sgn := 1.0 if n.dot(luz) > 0.0 else -1.0
	var esc := LEN / d.length()
	for y in 30:
		for x in 44:
			var p := Vector2(x + 0.5, y + 0.5) - _a
			var t := p.dot(u) * esc
			if t < t0 or t >= t1:
				continue
			var s := p.dot(n)
			var w := hw
			if tipo == "cab" and t < 0.8:
				w = hw - 1.0   # chanfro do topo da cabeça
			if absf(s) > w:
				continue
			# ponta rompida: o corte é um serrilhado
			if tipo == "cor" and t > LEN - 2.4:
				var dente := fmod(absf(s + 0.4) * 1.6, 2.2)
				if t > LEN - 2.4 + dente:
					continue
			var sl := s * sgn
			var c := ""
			match tipo:
				"cab", "por":
					c = face_hex(sl, hw, t, t0, t1)
				"arr":
					var k := sl / hw
					c = GOLD[4] if k > 0.45 else (GOLD[3] if k > -0.3 else GOLD[1])
				"cor":
					c = rosca(sl, hw, t, s)
					# ponta rompida: aço cru no corte (o dourado não cobriu)
					if t > LEN - 3.2:
						var k2 := sl / hw
						c = "st3" if k2 > 0.25 else ("st2" if k2 > -0.45 else "st1")
						if t > LEN - 1.4 and k2 > 0.5:
							c = "white"
					# o raro: a faixa de aviso da prensa pintada no corpo, logo depois da arruela
					if rare and t > ARR + 0.6 and t < ARR + 7.4:
						var k3 := sl / hw
						if fmod(t + s * 0.9 + 50.0, 3.4) < 1.6:
							c = "ink" if k3 < 0.45 else "d2"
						else:
							c = "y2" if k3 > 0.55 else ("y1" if k3 > -0.5 else "y0")
			P(lay, x, y, c)
	return lay

func parafuso(rare: bool) -> Image:
	var im: Image = L.blank(44, 30)
	var ordem := [
		["cor", ARR - 0.3, LEN, HW_BODY],
		["por", NUT0, NUT1, HW_NUT],
		["arr", HEAD - 0.2, ARR, HW_ARR],
		["cab", 0.0, HEAD, HW_HEAD],
	]
	for o in ordem:
		var lay := parte(rare, o[0], o[1], o[2], o[3])
		contorno(lay, "br0")
		blit(im, lay, 0, 0)
	# a linha br0 só vale DENTRO do parafuso (entre as peças): a de fora sai, o contorno ink entra no lugar
	var fora := []
	for y in 30:
		for x in 44:
			if cn(im.get_pixel(x, y)) != "br0":
				continue
			for dd in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var q: Vector2i = Vector2i(x, y) + dd
				if q.x < 0 or q.y < 0 or q.x >= 44 or q.y >= 30 or im.get_pixel(q.x, q.y).a == 0.0:
					fora.append(Vector2i(x, y))
					break
	for q in fora:
		im.set_pixelv(q, Color(0, 0, 0, 0))
	return im

## O "13" puncionado (fonte 3x5 de pontos batidos), tinta escura no fundo da marca, borda de cima clara.
const DIG := {
	"1": [".X", "XX", ".X", ".X", ".X"],
	"3": ["XXX", "..X", ".XX", "..X", "XXX"],
}

func puncao(im: Image, ch: String, x0: int, y0: int) -> void:
	var g: Array = DIG[ch]
	for yy in 5:
		for xx in g[0].length():
			if g[yy][xx] == "X":
				P(im, x0 + xx, y0 + yy, "br0")
				# a borda de baixo/direita da marca pega luz (metal empurrado pelo punção)
				if (yy == 4 or g[yy + 1][xx] != "X") and im.get_pixel(x0 + xx, y0 + yy + 1).a > 0.0 and cn(im.get_pixel(x0 + xx, y0 + yy + 1)) == "y1":
					P(im, x0 + xx, y0 + yy + 1, "y2")

func trofeu(rare: bool) -> Image:
	var im: Image = L.blank(44, 30)
	# pedestal de madeira com plaquinha (o mesmo dos outros troféus)
	L.R(im, 3, 23, 38, 7, "ink")
	L.R(im, 4, 24, 36, 1, "br3")
	L.R(im, 4, 25, 36, 2, "br2")
	L.R(im, 4, 27, 36, 2, "br1")
	L.R(im, 17, 26, 10, 2, "y1" if rare else "y0")
	P(im, 17, 26, "y2" if rare else "y1")
	# dois pinos de latão (suporte de museu), um sob a cabeça e um sob a porca
	var pino: Image = L.blank(44, 30)
	L.R(pino, 9, 15, 2, 8, "y0")
	L.R(pino, 9, 15, 1, 8, "y1")
	L.R(pino, 31, 19, 2, 4, "y0")
	L.R(pino, 31, 19, 1, 4, "y1")
	contorno(pino)
	blit(im, pino, 0, 0)
	var lay := parafuso(rare)
	contorno(lay)
	blit(im, lay, 0, 0)
	if rare:
		# ASSINADO: o 13 batido numa área lixada (lisa, clara) na cabeça, como número de peça puncionado
		for y in range(6, 13):
			for x in range(5, 14):
				var cc := cn(im.get_pixel(x, y))
				if cc in GOLD or cc == "white":
					P(im, x, y, "y1" if y < 12 else "y0")
		puncao(im, "1", 6, 7)
		puncao(im, "3", 9, 7)
		# halo pontilhado e brilhinhos (a regra dos raros)
		for y in range(1, 23):
			for x in 44:
				var e := Vector2((x - 22.0) / 21.0, (y - 12.0) / 11.0).length()
				if e > 0.88 and e < 1.12 and im.get_pixel(x, y).a == 0.0 and bayer(x, y) < -0.1:
					P(im, x, y, "y0")
		for q in [[22, 3], [38, 8], [3, 18], [27, 21]]:
			P(im, q[0], q[1] - 1, "y1")
			P(im, q[0] - 1, q[1], "y1")
			P(im, q[0] + 1, q[1], "y1")
			P(im, q[0], q[1] + 1, "y1")
			P(im, q[0], q[1], "white")
	else:
		P(im, 9, 5, "white")   # um brilho só no dourado
	return im

# ================================================================================================ prancha
func zoom(im: Image, k: int) -> Image:
	var s: Image = im.duplicate()
	s.resize(im.get_width() * k, im.get_height() * k, Image.INTERPOLATE_NEAREST)
	return s

func nicho(t: Image) -> Image:
	var ni: Image = L.blank(64, 38)
	ni.fill(L.col("br0"))
	L.R(ni, 1, 1, 62, 36, "d1")
	blit(ni, t, 10, 7)
	return ni

func carrega(rel: String) -> Image:
	if not FileAccess.file_exists(R + rel):
		return L.blank(44, 30)
	var im := Image.load_from_file(R + rel)
	im.convert(Image.FORMAT_RGBA8)
	return im

func prancha(tro: Array) -> Image:
	var W := 760
	var im: Image = L.blank(W, 420)
	im.fill(L.col("d1"))
	L.text(im, "FASE 10D2 - TROFEUS DA PRENSA (44X30, PIVO 22,29)", 12, 8, "y1", 2)
	L.text(im, "PALETA DE 45, SEM ALFA PARCIAL, SEM MODULATE. NICHO = TAMANHO REAL (1X) NA PRATELEIRA; AO LADO, 3X.", 12, 28, "g3")
	var urso := [carrega(OUT + "trophy_secret_perna.png"), carrega(OUT + "trophy_secret_perna_rare.png")]
	var linhas := [
		["PARAFUSO DA PRENSA DOURADO (COMUM)", tro[0], "PERNA DE BANCO DOURADA (URSO)", urso[0]],
		["PARAFUSO ASSINADO (RARO): 13 BATIDO + FAIXA DE AVISO", tro[1], "PERNA ASSINADA (URSO, RARO)", urso[1]],
	]
	var y := 48
	for ln in linhas:
		var x := 12
		for j in [0, 2]:
			L.text(im, ln[j], x, y, "cream")
			var t: Image = ln[j + 1]
			blit(im, nicho(t), x, y + 12)
			L.R(im, x + 72, y + 12, 44 * 3 + 4, 30 * 3 + 4, "br0")
			L.R(im, x + 73, y + 13, 44 * 3 + 2, 30 * 3 + 2, "d1")
			blit(im, zoom(t, 3), x + 74, y + 14)
			x += 380
		y += 120
	# a prateleira: os quatro lado a lado em 1x, como no esconderijo
	L.text(im, "NA PRATELEIRA (1X): URSO COMUM, URSO RARO, PRENSA COMUM, PRENSA RARO", 12, y, "y1")
	var sh: Image = L.blank(4 * 52 + 8, 40)
	sh.fill(L.col("br0"))
	L.R(sh, 1, 1, sh.get_width() - 2, 32, "d2")
	L.R(sh, 0, 33, sh.get_width(), 3, "br2")
	L.R(sh, 0, 36, sh.get_width(), 1, "br1")
	var ord := [urso[0], urso[1], tro[0], tro[1]]
	for i in 4:
		blit(sh, ord[i], 6 + i * 52, 33 - 30 + 0)
	blit(im, sh, 12, y + 12)
	blit(im, zoom(sh, 2), 12 + sh.get_width() + 20, y + 12)
	y += 12 + 80 + 8
	return im.get_region(Rect2i(0, 0, W, y))

func encaixa(im: Image) -> void:
	for yy in im.get_height():
		for xx in im.get_width():
			var c2 := im.get_pixel(xx, yy)
			if c2.a < 1.0 or cn(c2) == "":
				var best := "ink"
				var bd := 1e9
				for k in L.PAL_HEX:
					if k in ["f0", "f1", "f2"]:
						continue
					var pc: Color = L.col(k)
					var dd := (pc.r - c2.r) ** 2 + (pc.g - c2.g) ** 2 + (pc.b - c2.b) ** 2
					if dd < bd:
						bd = dd
						best = k
				im.set_pixel(xx, yy, L.col(best))

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	R = args[0].replace("\\", "/").trim_suffix("/") + "/"
	L = load(R + "tools/art/pixel_lib.gd").new()
	var tro := [trofeu(false), trofeu(true)]
	var nomes := ["trophy_cib.png", "trophy_cib_rare.png"]
	for i in 2:
		paleta_ok(tro[i], nomes[i])
		tro[i].save_png(R + OUT + nomes[i])
		print("gravado ", OUT + nomes[i], " ", tro[i].get_size())
	DirAccess.make_dir_recursive_absolute(R + "docs/arte/mockups/")
	var pr := prancha(tro)
	encaixa(pr)
	pr.save_png(R + "docs/arte/mockups/fase10d2_trofeus.png")
	print("ok prancha ", pr.get_size())
	quit()
