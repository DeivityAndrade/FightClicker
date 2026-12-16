extends SceneTree
## Fase 10f (Diretor de Arte): 3 CONCEITOS do DOJO NO FIM DA REALIDADE (local 6), para o dono escolher.
## A "Página em branco" (recomendado no escopo), B "Ilha dos lugares", C "Horizonte dobrado".
## PLACEHOLDER gerado por código, 100% original. Só grava mockups (nenhum sprite do jogo).
##
## Rodar de uma pasta temporária com project.godot vazio (não dispara import no projeto), sem nada em segundo plano:
##   godot --headless --path <tmp> --script <repo>/tools/art/make_conceito_fase10f_dojo.gd -- <repo>
##
## Grava em docs/arte/mockups/:
##   fase10f_dojo_a_pagina.png / _x2       conceito A, 640x360 (e 2x com HUD aproximado)
##   fase10f_dojo_b_ilha.png / _x2         conceito B
##   fase10f_dojo_c_horizonte.png / _x2    conceito C
##   fase10f_dojo_conceitos.png            prancha: os 3 lado a lado em 1x + cada um em 2x com notas
##   fase10f_dojo_sinal_x4.png             o sinal do último desafio nos 3 conceitos, ampliado
##
## Regras (escopo 10f §3.1 e F2/F4): mesma câmera dos locais (ponto de fuga 320,-28, chão de y 220 a 329, viga y 26..33, ganchos 258 e
## 336, saco em 336,183, lutador em 303,272, zona do alvo x 273..370 y 150..291 calma). Paleta de 45 cores; só o conceito A usa a rampa
## nova "pe" (pérola/papel, a 1 rampa permitida ao local 6 pelo §3). Sem modulate: luz e sombra andam na rampa. Nada de espaço
## estrelado, feixe ou verde (Visitante), sombra lilás (Vigia), brasa ou dourado de alma (Credor). Fundo parado.

const W := 640
const H := 360
const VPX := 320.0
const VPY := -28.0
const FY := 220
const BEAM_Y := 26
const ALVO := Rect2i(273, 150, 98, 142)
const PIL_L := Vector2i(164, 174)
const PIL_R := Vector2i(468, 478)

const P_FIGHTER := Vector2i(303, 272)
const P_BAG := Vector2i(336, 183)
const P_COACH := Vector2i(196, 236)
const P_ST1 := Vector2i(500, 256)
const P_ST3 := Vector2i(568, 318)
const P_TREAD := Vector2i(466, 324)
const P_DUMMY := Vector2i(192, 318)
const P_KICK := Vector2i(96, 302)
const P_SPEED := Vector2i(436, 46)
const P_ROPE := Vector2i(181, 112)
const P_SIGN := Vector2i(94, 214)    # canto de cima à esquerda do sinal (44x36); base da esteirinha em y 247
const GPIV := Vector2i(22, 67)

const PE_NAMES := ["pe0", "pe1", "pe2", "pe3"]
const PE_HEX := ["c4cbcc", "dadfdc", "eaece6", "f9f8f1"]

var L
var R = ""
var MOCK = ""
var MAN = {}
var _cache = {}
var PAL = {}

func _init() -> void:
	var args = OS.get_cmdline_user_args()
	R = args[0].replace("\\", "/").trim_suffix("/") + "/"
	MOCK = R + "docs/arte/mockups/"
	L = load(R + "tools/art/pixel_lib.gd").new()
	L.add_ramp(["st2", "st3", "pe0", "pe1", "pe2", "pe3"], ["", "", PE_HEX[0], PE_HEX[1], PE_HEX[2], PE_HEX[3]])
	for k in L.PAL_HEX:
		PAL[str(L.PAL_HEX[k]).to_lower()] = k
	for i in 4:
		PAL[PE_HEX[i]] = PE_NAMES[i]
	var f = FileAccess.open(R + "assets/sprites/manifest.json", FileAccess.READ)
	MAN = JSON.parse_string(f.get_as_text())
	f.close()
	var sc = {}
	sc["a"] = concept_a()
	sc["b"] = concept_b()
	sc["c"] = concept_c()
	var files = {"a": "fase10f_dojo_a_pagina", "b": "fase10f_dojo_b_ilha", "c": "fase10f_dojo_c_horizonte"}
	for k in ["a", "b", "c"]:
		var im: Image = sc[k]
		print("conceito ", k, ": pixels fora da paleta = ", off_palette(im))
		im.save_png(MOCK + files[k] + ".png")
		var hud: Image = im.duplicate()
		hud_strip(hud)
		sc[k + "_hud"] = hud
		scaled(hud, 2).save_png(MOCK + files[k] + "_x2.png")
	make_sign_sheet(sc)
	make_board(sc)
	print("10f dojo: conceitos gravados em ", MOCK)
	quit()

# ================================================================== util
func hw(y: float) -> float:
	return 250.0 * (y - VPY) / 248.0

func edge_y(x: float) -> float:
	## y da borda lateral do chão na coluna x (x < 70 ou x > 570)
	return absf(VPX - x) * 248.0 / 250.0 + VPY

func hsh(x: int, y: int, s: int) -> float:
	var n: int = (x * 374761393 + y * 668265263 + s * 982451653) & 0x7fffffff
	n = ((n ^ (n >> 13)) * 1274126177) & 0x7fffffff
	n = n ^ (n >> 16)
	return float(n & 0xffff) / 65535.0

func vn1(x: float, s: int) -> float:
	var i = floori(x)
	var f = x - i
	f = f * f * (3.0 - 2.0 * f)
	return lerpf(hsh(i, 0, s), hsh(i + 1, 0, s), f)

func vn2(x: float, y: float, s: int) -> float:
	var ix = floori(x)
	var iy = floori(y)
	var fx = x - ix
	var fy = y - iy
	fx = fx * fx * (3.0 - 2.0 * fx)
	fy = fy * fy * (3.0 - 2.0 * fy)
	return lerpf(lerpf(hsh(ix, iy, s), hsh(ix + 1, iy, s), fx), lerpf(hsh(ix, iy + 1, s), hsh(ix + 1, iy + 1, s), fx), fy)

func fbm1(x: float, s: int) -> float:
	return vn1(x, s) * 0.55 + vn1(x * 2.1, s + 1) * 0.3 + vn1(x * 4.3, s + 2) * 0.15

func fbm2(x: float, y: float, s: int) -> float:
	return vn2(x, y, s) * 0.55 + vn2(x * 2.1, y * 2.1, s + 1) * 0.3 + vn2(x * 4.3, y * 4.3, s + 2) * 0.15

func bay(x: int, y: int) -> float:
	return (L.BAYER[posmod(y, 4)][posmod(x, 4)] + 0.5) / 16.0

func pick(ramp: Array, t: float, x: int, y: int) -> String:
	var f = clampf(t, 0.0, 1.0) * float(ramp.size() - 1)
	var i = floori(f)
	if f - i > bay(x, y):
		i += 1
	return ramp[mini(i, ramp.size() - 1)]

func P(img: Image, x: int, y: int, c) -> void:
	L.P(img, x, y, c)

func inside(x: int, y: int) -> bool:
	return x >= 0 and y >= 0 and x < W and y < H

func sh(img: Image, x: int, y: int, n: int) -> void:
	if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height():
		return
	var c = img.get_pixel(x, y)
	if c.a > 0.0:
		img.set_pixel(x, y, L.shade(c, n))

func name_at(img: Image, x: int, y: int) -> String:
	return PAL.get(img.get_pixel(x, y).to_html(false).to_lower(), "")

func shade_ellipse(img: Image, cx: float, cy: float, rx: float, ry: float, n: int) -> void:
	for y in range(int(cy - ry) - 1, int(cy + ry) + 2):
		for x in range(int(cx - rx) - 1, int(cx + rx) + 2):
			var d = pow((x - cx) / rx, 2.0) + pow((y - cy) / ry, 2.0)
			if d < 0.5 or (d < 1.0 and (d - 0.5) / 0.5 < bay(x, y)):
				sh(img, x, y, n)

func blend(dst: Image, src: Image, x: int, y: int) -> void:
	dst.blend_rect(src, Rect2i(Vector2i.ZERO, src.get_size()), Vector2i(x, y))

func scaled(src: Image, k: int) -> Image:
	var s: Image = src.duplicate()
	s.resize(src.get_width() * k, src.get_height() * k, Image.INTERPOLATE_NEAREST)
	return s

func line_px(x0: int, y0: int, x1: int, y1: int) -> Array:
	var out = []
	var dx = absi(x1 - x0)
	var dy = -absi(y1 - y0)
	var sx = 1 if x0 < x1 else -1
	var sy = 1 if y0 < y1 else -1
	var err = dx + dy
	var x = x0
	var y = y0
	while true:
		out.append(Vector2i(x, y))
		if x == x1 and y == y1:
			break
		var e2 = 2 * err
		if e2 >= dy:
			err += dy
			x += sx
		if e2 <= dx:
			err += dx
			y += sy
	return out

func off_palette(img: Image) -> int:
	var n = 0
	for y in img.get_height():
		for x in img.get_width():
			var c = img.get_pixel(x, y)
			if c.a > 0.0 and not PAL.has(c.to_html(false).to_lower()):
				n += 1
	return n

# ================================================================== sprites do jogo (escala)
func spr(id: String) -> Dictionary:
	return MAN.sprites.get(id, {})

func frame_of(id: String, q := 0) -> Image:
	var key = "%s#%d" % [id, q]
	if _cache.has(key):
		return _cache[key]
	var e = spr(id)
	var img = Image.load_from_file(R + str(e.file).replace("res://", ""))
	img.convert(Image.FORMAT_RGBA8)
	var fw = int(e.frame_size[0])
	var fh = int(e.frame_size[1])
	var n = maxi(img.get_width() / fw, 1)
	var out = img.get_region(Rect2i(posmod(q, n) * fw, 0, fw, fh))
	_cache[key] = out
	return out

func pivot_of(id: String) -> Vector2i:
	var e = spr(id)
	return Vector2i(int(e.pivot[0]), int(e.pivot[1])) if e.has("pivot") else GPIV

func bbox(img: Image) -> Rect2i:
	var x0 = 9999
	var y0 = 9999
	var x1 = -1
	var y1 = -1
	for y in img.get_height():
		for x in img.get_width():
			if img.get_pixel(x, y).a > 0.0:
				x0 = mini(x0, x)
				y0 = mini(y0, y)
				x1 = maxi(x1, x)
				y1 = maxi(y1, y)
	return Rect2i(x0, y0, x1 - x0 + 1, y1 - y0 + 1)

func is_ink(c: Color) -> bool:
	return c.to_html(false).to_lower() == str(L.PAL_HEX["ink"])

func lum(c: Color) -> float:
	return c.r * 0.3 + c.g * 0.59 + c.b * 0.11

## troca cada cor (menos o contorno) por um tom da rampa do material, pela posição dela na escala claro/escuro da fonte.
## ramp_at(x, y, bb) devolve a rampa naquele pixel (permite retalhos).
func remat(src: Image, ramp_at: Callable, grain := 0.1, seed := 1) -> Image:
	var lums = []
	for y in src.get_height():
		for x in src.get_width():
			var c = src.get_pixel(x, y)
			if c.a > 0.0 and not is_ink(c):
				var l = snappedf(lum(c), 0.001)
				if not lums.has(l):
					lums.append(l)
	lums.sort()
	var bb = bbox(src)
	var out: Image = src.duplicate()
	for y in src.get_height():
		for x in src.get_width():
			var c = src.get_pixel(x, y)
			if c.a == 0.0 or is_ink(c):
				continue
			var t = float(lums.find(snappedf(lum(c), 0.001))) / maxf(lums.size() - 1, 1)
			var ramp: Array = ramp_at.call(x, y, bb)
			var i = clampi(roundi(t * (ramp.size() - 1)), 0, ramp.size() - 1)
			if hsh(x, y, seed) < grain:
				i = clampi(i - 1, 0, ramp.size() - 1)
			out.set_pixel(x, y, L.col(ramp[i]))
	return out

func opaque(img: Image, x: int, y: int) -> bool:
	if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height():
		return false
	var c = img.get_pixel(x, y)
	return c.a > 0.0 and not is_ink(c)

## remendo costurado
func patch(img: Image, r: Rect2i, ramp: Array, stitch: String) -> void:
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			if not opaque(img, x, y):
				continue
			var edge = x == r.position.x or x == r.end.x - 1 or y == r.position.y or y == r.end.y - 1
			var c: String = ramp[1]
			if y == r.position.y + 1 or x == r.position.x + 1:
				c = ramp[2]
			if y == r.end.y - 2 or x == r.end.x - 2:
				c = ramp[0]
			if edge:
				c = stitch if (x + y) % 2 == 0 else ramp[0]
			P(img, x, y, c)

## cinta de reforço (aço) atravessando a peça na linha y
func band(img: Image, y: int, top := "st3", mid := "st1", rivet := "white") -> void:
	for x in img.get_width():
		if opaque(img, x, y):
			P(img, x, y, top)
		if opaque(img, x, y + 1):
			P(img, x, y + 1, mid)
		if opaque(img, x, y + 2):
			P(img, x, y + 2, "ink" if x % 2 == 0 else mid)
		if opaque(img, x, y) and posmod(x, 6) == 3:
			P(img, x, y + 1, rivet)

## cinta de corda (espiral)
func rope_band(img: Image, y: int, c1: String, c2: String) -> void:
	for x in img.get_width():
		for k in 3:
			if opaque(img, x, y + k):
				P(img, x, y + k, c1 if posmod(x + k, 3) != 0 else c2)

## rachadura costurada (a escola reage à escala)
func crack(img: Image, pts: Array, stitch: String) -> void:
	for i in pts.size() - 1:
		var a: Vector2i = pts[i]
		var b: Vector2i = pts[i + 1]
		for p in line_px(a.x, a.y, b.x, b.y):
			if opaque(img, p.x, p.y):
				P(img, p.x, p.y, "ink")
				if opaque(img, p.x + 1, p.y):
					sh(img, p.x + 1, p.y, 1)
	for i in range(0, pts.size() - 1):
		var a: Vector2i = pts[i]
		var b: Vector2i = pts[i + 1]
		var m = (a + b) / 2
		for d in [-2, 2]:
			if opaque(img, m.x + d, m.y):
				P(img, m.x + d, m.y, stitch)
		if opaque(img, m.x - 1, m.y - 1):
			P(img, m.x - 1, m.y - 1, stitch)
		if opaque(img, m.x + 1, m.y + 1):
			P(img, m.x + 1, m.y + 1, stitch)

# ================================================================== aparelhos do dojo (conceito: mesma forma, material do conceito)
const EQ := {"bag": "bag_l1_idle_gym", "speed": "speed_bag_l1_wall_gym", "rope": "rope_l1_idle_gym",
	"tread": "treadmill_l1_idle_gym", "dummy": "grappling_dummy_l1_rest_gym", "kick": "kick_bag_l1_rest_gym"}

func equip(kind: String) -> Dictionary:
	var out = {}
	var CANVAS = ["g2", "g3", "cream", "white"]
	var CANVAS_A = ["g3", "cream", "cream", "white"]
	var WOOD = ["br0", "br1", "br2", "br3"]
	var LEATHER = ["br0", "br1", "br2", "br3"]
	var BLUE = ["b0", "b1", "b2", "b3"]
	var ROPE = ["br1", "br3", "cream", "white"]
	var RED = ["r0", "r1", "r2", "r3"]
	var BLACK = ["ink", "d1", "d2", "g0"]
	var STEEL = ["st0", "st1", "st2", "st3"]
	var OCHRE = ["br1", "br2", "br3", "y0"]
	for item in EQ:
		var src = frame_of(EQ[item], 0)
		var im: Image
		var bb = bbox(src)
		match kind:
			"a":
				var m: Array = {"bag": CANVAS_A, "speed": WOOD, "rope": ROPE, "tread": WOOD, "dummy": OCHRE, "kick": CANVAS_A}[item]
				im = remat(src, func(_x, _y, _b): return m, 0.08, 3)
			"b":
				# retalhos dos 5 locais: vermelho da garagem, branco do complexo, couro da academia, aço do centro
				var parts: Array = [RED, CANVAS, LEATHER]
				if item == "dummy" or item == "kick":
					im = remat(src, func(x, _y, b: Rect2i): return parts[clampi((x - b.position.x) * 3 / maxi(b.size.x, 1), 0, 2)], 0.08, 4)
				elif item == "tread":
					im = remat(src, func(_x, y, b: Rect2i): return STEEL if y < b.position.y + b.size.y * 2 / 3 else BLACK, 0.06, 4)
				elif item == "speed":
					im = remat(src, func(_x, y, b: Rect2i): return WOOD if y < b.position.y + 10 else RED, 0.06, 4)
				elif item == "rope":
					im = remat(src, func(_x, y, _b): return ROPE if (y / 6) % 2 == 0 else RED, 0.0, 4)
				else:
					im = remat(src, func(_x, y, b: Rect2i): return parts[clampi((y - b.position.y) * 3 / maxi(b.size.y, 1), 0, 2)], 0.08, 4)
			"c":
				var m: Array = {"bag": BLUE, "speed": WOOD, "rope": ROPE, "tread": WOOD, "dummy": BLUE, "kick": BLUE}[item]
				im = remat(src, func(_x, _y, _b): return m, 0.08, 5)
		decorate(im, kind, item, bbox(im))
		out[item] = im
	return out

func decorate(im: Image, kind: String, item: String, b: Rect2i) -> void:
	var x0 = b.position.x
	var y0 = b.position.y
	var w = b.size.x
	var h = b.size.y
	match item:
		"bag":
			if kind == "a":
				# faixa azul da escola, remendo de couro, cinta de aço embaixo, rachadura costurada
				for y in range(y0 + h * 22 / 100, y0 + h * 22 / 100 + 4):
					for x in range(x0, x0 + w):
						if opaque(im, x, y):
							P(im, x, y, "b1" if y > y0 + h * 22 / 100 else "b2")
				patch(im, Rect2i(x0 + 4, y0 + h * 48 / 100, 10, 11), ["br1", "br2", "br3"], "cream")
				band(im, y0 + h * 80 / 100)
				crack(im, [Vector2i(x0 + w - 9, y0 + h * 34 / 100), Vector2i(x0 + w - 12, y0 + h * 42 / 100), Vector2i(x0 + w - 9, y0 + h * 52 / 100), Vector2i(x0 + w - 11, y0 + h * 60 / 100)], "b2")
			elif kind == "b":
				# costuras de fita prata entre os retalhos + um X de fita
				for k in [1, 2]:
					var yy = y0 + h * k / 3 - 1
					for x in range(x0, x0 + w):
						for d in 2:
							if opaque(im, x, yy + d):
								P(im, x, yy + d, "st3" if d == 0 else "st2")
				band(im, y0 + h * 86 / 100)
				crack(im, [Vector2i(x0 + 8, y0 + h * 40 / 100), Vector2i(x0 + 11, y0 + h * 48 / 100), Vector2i(x0 + 8, y0 + h * 58 / 100)], "r2")
				patch(im, Rect2i(x0 + w - 14, y0 + h * 42 / 100, 9, 10), ["st1", "st2", "st3"], "white")
			else:
				for f in [16, 50, 74]:
					rope_band(im, y0 + h * f / 100, "cream", "br3")
				patch(im, Rect2i(x0 + w - 15, y0 + h * 28 / 100, 10, 12), ["br1", "br2", "y0"], "cream")
				band(im, y0 + h * 88 / 100)
				crack(im, [Vector2i(x0 + 7, y0 + h * 56 / 100), Vector2i(x0 + 10, y0 + h * 62 / 100), Vector2i(x0 + 7, y0 + h * 69 / 100)], "cream")
		"kick":
			if kind == "a":
				for f in [20, 72]:
					for x in range(x0 + w * f / 100, x0 + w * f / 100 + 3):
						for y in range(y0, y0 + h):
							if opaque(im, x, y):
								P(im, x, y, "b1" if x > x0 + w * f / 100 else "b2")
				patch(im, Rect2i(x0 + w * 40 / 100, y0 + 3, 12, 8), ["br1", "br2", "br3"], "cream")
			elif kind == "c":
				for f in [18, 50, 80]:
					for x in range(x0 + w * f / 100, x0 + w * f / 100 + 3):
						for y in range(y0, y0 + h):
							if opaque(im, x, y):
								P(im, x, y, "cream" if posmod(x + y, 3) != 0 else "br3")
		"dummy":
			if kind != "b":
				patch(im, Rect2i(x0 + w / 2 - 4, y0 + 4, 9, 8), ["br1", "br2", "br3"] if kind == "a" else ["br1", "br2", "y0"], "cream")
		"tread":
			if kind != "b":
				band(im, y0 + h - 8)

# ================================================================== o sinal do último desafio (F4)
## Um lugar de treino vazio, gasto e com marcas recentes: esteirinha de palha gasta com dois pés marcados e um poste de madeira
## com a amarração desfiada na altura do punho, lasca nova no topo e farpas frescas no chão. Nada da escola nem de alguém:
## sem cor da escola, sem luva, faixa, nome ou rosto. 44x36; base em (P_SIGN + 0,33).
func sign_img() -> Image:
	var m: Image = L.blank(44, 36)
	# esteirinha (trapézio no chão)
	for y in range(23, 34):
		var t = float(y - 23) / 10.0
		var xa = int(lerpf(6.0, 2.0, t))
		var xb = int(lerpf(37.0, 41.0, t))
		for x in range(xa, xb + 1):
			var c = "br3" if y % 2 == 0 else "y0"
			if posmod(x * 2 + y * 3, 9) == 0:
				c = "br3"
			if y == 23 or y == 33 or x <= xa or x >= xb:
				c = "br1"
			elif y == 24:
				c = "br2"
			P(m, x, y, c)
	# gasto: dois pés lisos e escuros (base aberta, um à frente), polido onde o pé gira
	for e in [[14.0, 30.0, 3.6, 1.4], [26.0, 26.5, 3.4, 1.2]]:
		for y in range(23, 34):
			for x in range(2, 42):
				var d = pow((x - e[0]) / e[2], 2.0) + pow((y - e[1]) / e[3], 2.0)
				if d < 1.0 and m.get_pixel(x, y).a > 0.0:
					P(m, x, y, "br2")
				if d < 0.25:
					P(m, x, y, "br3")
	P(m, 16, 30, "cream")
	P(m, 27, 26, "cream")
	# arranhão novo na palha
	for p in [Vector2i(20, 28), Vector2i(21, 28), Vector2i(22, 29), Vector2i(31, 31), Vector2i(32, 31)]:
		P(m, p.x, p.y, "br1")
	# canto da frente desfiado
	for p in [Vector2i(2, 33), Vector2i(3, 33), Vector2i(2, 32)]:
		m.set_pixel(p.x, p.y, Color(0, 0, 0, 0))
	for p in [Vector2i(1, 34), Vector2i(3, 34), Vector2i(0, 33)]:
		P(m, p.x, p.y, "br3")
	# poste de madeira velha
	for y in range(1, 25):
		for x in range(30, 36):
			var c = "br1"
			if x == 31:
				c = "br2"
			elif x == 32 and hsh(x, y, 5) < 0.7:
				c = "br2"
			elif x == 35:
				c = "br0"
			P(m, x, y, c)
	# amarração desfiada na altura do punho
	for y in range(8, 15):
		for x in range(30, 36):
			P(m, x, y, "cream" if posmod(x + y, 3) != 0 else "br3")
	# fiapos soltos e o oco escuro do uso (o lado batido)
	for p in [Vector2i(29, 9), Vector2i(28, 10), Vector2i(29, 12), Vector2i(36, 11), Vector2i(37, 12)]:
		P(m, p.x, p.y, "cream")
	for p in [Vector2i(30, 10), Vector2i(30, 11), Vector2i(31, 11), Vector2i(30, 12)]:
		P(m, p.x, p.y, "br1")
	# lasca nova no topo (madeira crua clara = recente)
	P(m, 33, 1, "y1")
	P(m, 34, 2, "y1")
	P(m, 33, 2, "ink")
	P(m, 33, 3, "ink")
	P(m, 32, 4, "ink")
	P(m, 34, 3, "y0")
	# farpas frescas caídas na esteira
	for p in [Vector2i(27, 24), Vector2i(29, 26), Vector2i(37, 25), Vector2i(23, 25)]:
		P(m, p.x, p.y, "y1")
	var o: Image = L.outlined(m)
	return o

func draw_sign(img: Image, tint := 0) -> void:
	var s = sign_img()
	shade_ellipse(img, P_SIGN.x + 22, P_SIGN.y + 31, 22.0, 4.0, -1)
	if tint != 0:
		for y in s.get_height():
			for x in s.get_width():
				var c = s.get_pixel(x, y)
				if c.a > 0.0 and not is_ink(c) and y > 22:
					s.set_pixel(x, y, L.shade(c, tint))
	blend(img, s, P_SIGN.x - 1, P_SIGN.y - 1)

# ================================================================== gente + aparelhos (escala)
func person(img: Image, id: String, pos: Vector2i, q := 0, flip := false) -> void:
	var fr = frame_of(id, q)
	if flip:
		fr = fr.duplicate()
		fr.flip_x()
	shade_ellipse(img, pos.x, pos.y, 11.0, 2.6, -1)
	var pv = pivot_of(id)
	blend(img, fr, pos.x - pv.x, pos.y - pv.y)

func hang_bag(img: Image, eq: Dictionary, rope_c := ["br3", "cream"]) -> void:
	for y in range(BEAM_Y + 8, P_BAG.y + 2):
		P(img, P_BAG.x - 1, y, "ink")
		P(img, P_BAG.x + 2, y, "ink")
		P(img, P_BAG.x, y, rope_c[1 if posmod(y, 3) == 0 else 0])
		P(img, P_BAG.x + 1, y, rope_c[1 if posmod(y + 1, 3) != 0 else 0])
	for x in range(P_BAG.x - 2, P_BAG.x + 4):
		P(img, x, BEAM_Y + 8, "ink")
		P(img, x, BEAM_Y + 9, "st2")
	blend(img, eq.bag, P_BAG.x - 20, P_BAG.y)

func floor_items(img: Image, eq: Dictionary, sign_tint := 0) -> void:
	var items = []
	items.append([P_SIGN.y + 33, draw_sign.bind(img, sign_tint)])
	items.append([P_COACH.y, person.bind(img, "coach_idle_gym", P_COACH, 0, false)])
	items.append([P_ST1.y, person.bind(img, "student_1", P_ST1, 1, true)])
	items.append([P_ST3.y, person.bind(img, "student_3", P_ST3, 2, true)])
	items.append([P_FIGHTER.y, person.bind(img, "fighter_idle_glove_l3_disc", P_FIGHTER, 0, false)])
	items.append([P_TREAD.y, floor_obj.bind(img, eq.tread, P_TREAD, Vector2i(43, 41), 42.0)])
	items.append([P_DUMMY.y, floor_obj.bind(img, eq.dummy, P_DUMMY, Vector2i(32, 27), 30.0)])
	items.append([P_KICK.y, floor_obj.bind(img, eq.kick, P_KICK, Vector2i(40, 25), 38.0)])
	items.sort_custom(func(a, b): return a[0] < b[0])
	for it in items:
		it[1].call()

func floor_obj(img: Image, src: Image, pos: Vector2i, piv: Vector2i, rx: float) -> void:
	shade_ellipse(img, pos.x, pos.y - 1, rx, 3.8, -1)
	blend(img, src, pos.x - piv.x, pos.y - piv.y)

func speed_and_rope(img: Image, eq: Dictionary, arm: bool, wood := ["br0", "br1", "br2"]) -> void:
	if arm:
		# mão-francesa saindo do pilar direito até a tábua da pera
		for x in range(P_SPEED.x - 4, PIL_R.x):
			P(img, x, P_SPEED.y - 3, "ink")
			P(img, x, P_SPEED.y - 2, wood[2])
			P(img, x, P_SPEED.y - 1, wood[1])
			P(img, x, P_SPEED.y, "ink")
		for i in 14:
			P(img, PIL_R.x - 1 - i, P_SPEED.y + i, "ink")
			P(img, PIL_R.x - 2 - i, P_SPEED.y + i, wood[1])
			P(img, PIL_R.x - 3 - i, P_SPEED.y + i, "ink")
	blend(img, eq.speed, P_SPEED.x - 24, P_SPEED.y)
	# pino no pilar esquerdo + corda
	for x in range(PIL_L.y, P_ROPE.x + 2):
		P(img, x, P_ROPE.y - 2, "ink")
		P(img, x, P_ROPE.y - 1, wood[2])
		P(img, x, P_ROPE.y, "ink")
	blend(img, eq.rope, P_ROPE.x - 9, P_ROPE.y)

## pilar de madeira (x0..x1), com rim de luz do lado de fora
func pillar(img: Image, x0: int, x1: int, y0: int, y1: int, ramp: Array, rim_l: String, rim_r: String, seed: int) -> void:
	var wdt = x1 - x0
	for y in range(y0, y1):
		for x in range(x0, x1 + 1):
			var i = x - x0
			var c: String
			if i == 0 or i == wdt:
				c = "ink"
			elif i == 1:
				c = rim_l
			elif i == wdt - 1:
				c = rim_r
			else:
				var t = 0.55 + 0.35 * sin(float(i - 1) / float(wdt - 2) * PI) - 0.25
				t += (vn2(i * 0.9, y * 0.05, seed) - 0.5) * 0.35
				c = pick(ramp, t, x, y)
			P(img, x, y, c)
	# base de pedra
	for y in range(y1 - 8, y1 + 2):
		for x in range(x0 - 2, x1 + 3):
			var c = "g2"
			if y == y1 - 8 or y == y1 + 1 or x == x0 - 2 or x == x1 + 2:
				c = "ink"
			elif y == y1 - 7:
				c = "g3"
			elif y == y1:
				c = "g1"
			P(img, x, y, c)

func beam(img: Image, xa: int, xb: int, ramp: Array, under: String, seed: int) -> void:
	for x in range(xa, xb + 1):
		for y in range(BEAM_Y - 1, BEAM_Y + 9):
			var c: String
			if y == BEAM_Y - 1 or y == BEAM_Y + 8 or x == xa or x == xb:
				c = "ink"
			elif y == BEAM_Y:
				c = ramp[3]
			elif y == BEAM_Y + 7:
				c = under
			elif y == BEAM_Y + 6:
				c = ramp[1]
			else:
				c = pick(ramp, 0.45 + (vn2(x * 0.08, y * 0.9, seed) - 0.5) * 0.6, x, y)
			P(img, x, y, c)
	for hx in [258, 336]:
		for y in range(BEAM_Y + 8, BEAM_Y + 11):
			P(img, hx - 1, y, "ink")
			P(img, hx + 2, y, "ink")
			P(img, hx, y, "st2")
			P(img, hx + 1, y, "st3")

# ================================================================== CONCEITO A — PÁGINA EM BRANCO
## A sala de madeira da escola de pé num vazio claro de papel. O que está perto do treino está "desenhado e pintado"; para as bordas
## o desenho vai ficando inacabado: aguada de madeira que termina com a borda mais escura, depois só o traço do lápis, depois as
## linhas de construção, depois papel. Ao fundo, colinas de papel rasgado em camadas. Luz sem fonte: sem sombra projetada, só contato.
func wash_wall(x: int, y: int) -> float:
	## > 0 = a aguada de cor chegou ali (mancha em volta do treino, borda irregular)
	return 1.0 - pow((x - 322.0) / 182.0, 2.0) - pow((y - 158.0) / 118.0, 2.0) + 0.42 * (fbm2(x / 26.0, y / 20.0, 201) - 0.5)

func wash_floor(u: float, y: int) -> float:
	return 1.0 - pow(u / 0.74, 2.0) + 0.32 * clampf((y - 222.0) / 100.0, 0.0, 1.0) + 0.5 * (fbm2(u * 9.0, y / 14.0, 202) - 0.5)

func concept_a() -> Image:
	var img: Image = L.blank(W, H)
	var PR = ["pe1", "pe2", "pe3"]
	# 1) a página: papel claro, luz sem fonte (só um véu um pouco mais escuro nos cantos)
	for y in H:
		for x in W:
			var v = 0.85 - 0.55 * pow(absf(x - 320.0) / 340.0, 2.0) - 0.35 * pow(absf(y - 190.0) / 220.0, 2.0)
			P(img, x, y, pick(PR, v, x, y))
	for y in H:
		for x in W:
			var hh = hsh(x, y, 7)
			if hh < 0.006:
				sh(img, x, y, -1)
	for i in 140:
		var x = int(hsh(i, 1, 8) * W)
		var y = int(hsh(i, 2, 8) * H)
		var dx = 1 if hsh(i, 3, 8) < 0.5 else -1
		for k in 2 + int(hsh(i, 4, 8) * 4):
			sh(img, x + k * dx, y + (k + i) % 2, -1)
	# 2) lápis azul de construção (o de desenhista): horizonte, serra só em contorno, grade do chão que continua pela página
	var HZ = 204
	for x in W:
		if x % 7 != 6:
			P(img, x, HZ, "b3")
	var prev = -1
	for x in range(-4, W + 4, 3):
		var top = int(HZ - 8 - 38.0 * pow(fbm1(x * 0.012, 211), 2.2) * 2.0)
		if prev >= 0 and not (x > 236 and x < 404):
			for p in line_px(x - 3, prev, x, top):
				if bay(p.x, p.y) < 0.8:
					P(img, p.x, p.y, "b3")
		prev = top
	# hachura solta na sombra das serras
	for x in range(0, W):
		var top = int(HZ - 8 - 38.0 * pow(fbm1(x * 0.012, 211), 2.2) * 2.0)
		if x > 236 and x < 404:
			continue
		for y in range(top + 2, HZ):
			if posmod(x + y, 5) == 0 and fbm1(x * 0.03, 212) > 0.55 and bay(x, y) < 0.6:
				P(img, x, y, "pe0")
	# grade do chão em perspectiva, além do tablado, sumindo
	for uu in [-3.2, -2.6, -2.1, -1.7, -1.35, 1.35, 1.7, 2.1, 2.6, 3.2]:
		for y in range(HZ + 1, H):
			var x = int(VPX + uu * hw(y))
			var fade = 1.0 - absf(absf(uu) - 1.0) / 2.6
			if inside(x, y) and bay(x, y) < fade and y % 2 == 0:
				P(img, x, y, "b3")
	for zy in [212, 226, 244, 266, 294, 328]:
		for x in W:
			var d = absf(x - VPX) / hw(zy)
			if d > 1.0 and bay(x, zy) < 1.2 - d * 0.45 and x % 3 != 0:
				P(img, x, zy, "b3")
	# linhas de fuga compridas no alto (tracejadas, fora do miolo)
	for tx in [-300, -150, 790, 940]:
		var n = 0
		for p in line_px(int(VPX), int(VPY), tx, 400):
			n += 1
			if inside(p.x, p.y) and p.y < HZ and n % 4 != 0 and (p.x < 200 or p.x > 440):
				P(img, p.x, p.y, "b3")
	# 3) papéis soltos e aparas de madeira boiando (parados)
	for s in [[30, 78, 11, 7, 1], [118, 44, 7, 5, -1], [58, 150, 6, 4, 1], [566, 44, 10, 6, -1], [606, 122, 7, 5, 1], [524, 172, 5, 4, 1]]:
		paper_scrap(img, s[0], s[1], s[2], s[3], s[4])
	for s in [[146, 98], [530, 108], [34, 230], [600, 236], [236, 46]]:
		shaving(img, s[0], s[1])
	# 4) parede de tábuas: o lápis (grafite) desenhou tudo; a aguada de cor só chegou em volta do treino
	var WALLW = ["br2", "br3", "cream", "cream"]
	for x in range(64, 577):
		if (x >= PIL_L.x and x <= PIL_L.y) or (x >= PIL_R.x and x <= PIL_R.y):
			continue
		var bi = floori((x - 70) / 13.0)
		var bx = posmod(x - 70, 13)
		var wing = clampf((absf(x - 320.0) - 150.0) / 110.0, 0.0, 1.0)
		for y in range(BEAM_Y + 9, FY):
			var f = wash_wall(x, y)
			if f > 0.0:
				var tone = 0.42 + (hsh(bi, 0, 22) - 0.5) * 0.3 + (vn2(bx * 0.35 + bi * 3.0, y * 0.045, 23) - 0.5) * 0.3
				var c = pick(WALLW, tone, x, y)
				if bx == 0:
					c = "br1"
				elif bx == 12:
					c = "br2"
				if f < 0.045:
					c = "br2" if bx != 0 else "br1"
				if y >= 208:
					c = "br3" if y == 208 else ("br0" if y == 219 else ("br1" if y >= 214 else "br2"))
				P(img, x, y, c)
			else:
				# só o traço: contorno das tábuas, rodapé e um pouco de hachura, sumindo para as alas
				var dens = 1.0 - wing * 0.85
				if bx == 0 and bay(x, y) < dens and (y % 3 != 2):
					P(img, x, y, "g2")
				elif (y == 208 or y == 219) and bay(x, y) < dens:
					P(img, x, y, "g2")
				elif f > -0.12 and posmod(x - y, 4) == 0 and bay(x, y) < dens * 0.8:
					P(img, x, y, "g3")
	# nós da madeira (só na parte pintada)
	for bi in range(8, 32):
		var kx = 70 + bi * 13 + 6
		var ky = int(80 + hsh(bi, 4, 25) * 110)
		if hsh(bi, 3, 25) < 0.4 and wash_wall(kx, ky) > 0.15 and ky < 200:
			for p in [Vector2i(0, 0), Vector2i(-1, 1), Vector2i(1, 1), Vector2i(0, 2)]:
				P(img, kx + p.x, ky + p.y, "br1")
			P(img, kx, ky + 1, "br2")
	# R da escola pintado na parede
	var Rimg: Image = L.blank(24, 32)
	L.text(Rimg, "R", 0, 0, "b1", 4)
	for y in 32:
		for x in 24:
			if Rimg.get_pixel(x, y).a > 0.0 and hsh(x, y, 61) > 0.05:
				P(img, 228 + x, 128 + y, "b2" if y < 4 else "b1")
	# 5) chão: aguada de madeira no meio, contorno das tábuas a lápis para fora
	var WOOD = ["br1", "br2", "br2", "br3"]
	for y in range(FY, H):
		var hwy = hw(y)
		var Zw = 6200.0 / (y - VPY)
		var jw = 6200.0 / (pow(y - VPY, 2.0) * 2.2)
		var ppx = 22.0 * hwy / 250.0
		for x in W:
			var u = (x - VPX) / hwy
			var a = absf(u)
			if a > 1.0:
				continue
			var X = u * 250.0
			var kf = (X + 11.0) / 22.0
			var k = floori(kf)
			var fu = kf - k
			var sf = Zw / 2.2 + hsh(k, 0, 3) * 1.7
			var seg = floori(sf)
			var fz = sf - seg
			var on_edge = fu * ppx < 1.0
			var on_joint = fz < jw
			var f = wash_floor(u, y)
			if f > 0.0:
				var tone = 0.5 + (hsh(k, seg, 5) - 0.5) * 0.5 + (vn2(fu * 3.0 + k * 13.0, Zw * 0.9, 9) - 0.5) * 0.25
				tone += 0.18 * (1.0 - smoothstep(0.0, 0.5, a))
				if y < 225 and a < 0.62:
					tone -= 0.25 * (225.0 - y)
				var c = pick(WOOD, tone, x, y)
				if on_edge or on_joint:
					c = "br1"
				if f < 0.05:
					c = "br1" if (on_edge or on_joint) else "br2"
					if bay(x, y) < 0.5:
						c = "br1"
				P(img, x, y, c)
			else:
				var dens = clampf(1.0 + f * 1.6, 0.0, 1.0)
				if (on_edge or on_joint) and bay(x, y) < dens:
					P(img, x, y, "g2")
				elif f > -0.15 and posmod(x + y, 4) == 0 and hsh(k, seg, 12) < 0.5:
					P(img, x, y, "pe0")
				elif a > 0.985 and y % 2 == 0:
					P(img, x, y, "g3")
	# 6) pilares e viga (acabados) e a viga terminando em traço
	pillar(img, PIL_L.x, PIL_L.y, BEAM_Y, 222, ["br0", "br1", "br2", "br3"], "pe3", "br1", 51)
	pillar(img, PIL_R.x, PIL_R.y, BEAM_Y, 222, ["br0", "br1", "br2", "br3"], "br1", "pe3", 52)
	beam(img, 146, 494, ["br0", "br1", "br2", "br3"], "br0", 53)
	for side in [[145, 84, -1], [495, 556, 1]]:
		var n = absi(side[1] - side[0])
		for i in n:
			var x: int = side[0] + i * side[2]
			var dens = 1.0 - float(i) / n
			if bay(x, 0) < dens:
				P(img, x, BEAM_Y - 1, "g2")
			if bay(x, 1) < dens:
				P(img, x, BEAM_Y + 8, "g2")
		var ex: int = side[1] - side[2] * 4
		for y in range(BEAM_Y - 1, BEAM_Y + 9):
			if y % 2 == 0:
				P(img, ex, y, "g3")
	# 7) aparelhos, sinal e gente (o sinal é a única coisa pintada no canto que ainda é só lápis)
	var eq = equip("a")
	speed_and_rope(img, eq, true)
	hang_bag(img, eq)
	floor_items(img, eq)
	return img

func paper_scrap(img: Image, x0: int, y0: int, w: int, h: int, tilt: int) -> void:
	for y in h:
		for x in w:
			var sx = x0 + x + (y * tilt) / 3
			sh(img, sx + 2, y0 + y + 3, -1)
	for y in h:
		for x in w:
			var sx = x0 + x + (y * tilt) / 3
			if (x == w - 1 or y == 0) and hsh(sx, y0 + y, 71) < 0.35:
				continue
			P(img, sx, y0 + y, "pe3" if y > 0 else "white")
			if x == 0 or y == h - 1:
				P(img, sx, y0 + y, "pe1")

func shaving(img: Image, x0: int, y0: int) -> void:
	var s: Image = L.blank(9, 6)
	for p in [[0, 4, "br2"], [1, 3, "br3"], [2, 2, "br3"], [3, 1, "y0"], [4, 1, "y0"], [5, 1, "br3"], [6, 2, "br3"], [7, 3, "br2"], [6, 4, "br2"], [5, 4, "br1"]]:
		P(s, p[0], p[1], p[2])
	L.stamp(img, s, x0, y0, true)
	sh(img, x0 + 3, y0 + 9, -1)
	sh(img, x0 + 4, y0 + 9, -1)
	sh(img, x0 + 5, y0 + 9, -1)

# ================================================================== CONCEITO B — ILHA DOS LUGARES
## A sala montada com pedaços dos 5 locais da escola (garagem, academia, templo, centro, complexo), costurados com tábua, chapa,
## corda e fita, numa ilha que boia num céu calmo; outros pedaços boiam longe. Pelas frestas do chão se vê o céu embaixo.
const B_SEAMS := [-0.62, -0.22, 0.2, 0.6]

func b_zone(u: float, Zw: float) -> Array:
	## [zona 0..4, distância (em u) até a costura mais perto]
	var z = 0
	var best = 9.0
	for i in B_SEAMS.size():
		var s: float = B_SEAMS[i] + 0.05 * (vn1(Zw * 2.6, 70 + i) - 0.5) * 2.0
		if u > s:
			z = i + 1
		best = minf(best, absf(u - s))
	return [z, best]

func sky_b(x: int, y: int) -> String:
	var t = clampf((y + 10.0) / 230.0, 0.0, 1.0)
	t = pow(t, 0.85)
	t += 0.05 * (fbm2(x / 60.0, y / 14.0, 81) - 0.5)
	return pick(["st1", "b2", "b3", "st3", "white"], t, x, y)

func concept_b() -> Image:
	var img: Image = L.blank(W, H)
	# 1) céu calmo, sem sol
	for y in H:
		for x in W:
			P(img, x, y, sky_b(x, y))
	# nuvens compridas e calmas
	for c in [[90.0, 104.0, 110.0, 6.0], [560.0, 78.0, 120.0, 7.0], [430.0, 160.0, 140.0, 4.0], [160.0, 182.0, 160.0, 4.0], [600.0, 196.0, 80.0, 3.0]]:
		for y in range(int(c[1] - c[3] - 3), int(c[1] + c[3] + 3)):
			for x in range(int(c[0] - c[2] - 4), int(c[0] + c[2] + 4)):
				var f = 1.0 - pow((x - c[0]) / c[2], 2.0) - pow((y - c[1]) / c[3], 2.0) + 0.4 * (fbm2(x / 14.0, y / 4.0, 82) - 0.5)
				if f > 0.0:
					P(img, x, y, "white" if (f > 0.35 or bay(x, y) < f * 2.5) else "st3")
					if y > c[1] + c[3] * 0.4 and f < 0.3:
						P(img, x, y, "b3")
	# 2) pedaços boiando longe (névoa de distância)
	far_island(img, 44, 140, 26, "car")
	far_island(img, 600, 96, 22, "araucaria")
	far_island(img, 112, 52, 14, "ring")
	far_island(img, 548, 160, 16, "glass")
	far_island(img, 236, 196, 10, "lamp")
	# 3) paredes: 5 retalhos de parede com o topo quebrado
	b_wall(img)
	# 4) chão em retalhos
	for y in range(FY, H):
		var hwy = hw(y)
		var Zw = 6200.0 / (y - VPY)
		var jw = 6200.0 / (pow(y - VPY, 2.0) * 2.2)
		for x in W:
			var u = (x - VPX) / hwy
			if absf(u) > 1.0:
				continue
			var zb = b_zone(u, Zw)
			var z: int = zb[0]
			var c = b_floor(z, u, Zw, jw, hwy, x, y)
			if zb[1] * hwy < 1.0:
				c = "ink"
			elif zb[1] * hwy < 2.0:
				c = PAL.get(L.shade(L.col(c), -1).to_html(false), c)
			P(img, x, y, c)
	# costura do chão: grampos de aço e frestas com o céu embaixo
	for i in B_SEAMS.size():
		for y in range(FY + 3, 330, 7):
			var Zw = 6200.0 / (y - VPY)
			var s: float = B_SEAMS[i] + 0.05 * (vn1(Zw * 2.6, 70 + i) - 0.5) * 2.0
			var x = int(VPX + s * hw(y))
			if hsh(i, y, 90) < 0.5:
				for d in range(-2, 3):
					P(img, x + d, y, "st3" if d != 0 else "st1")
				P(img, x - 2, y + 1, "ink")
				P(img, x + 2, y + 1, "ink")
	for g in [[2, 232, 4], [0, 300, 3], [3, 246, 3]]:
		var y: int = g[1]
		var Zw = 6200.0 / (y - VPY)
		var s: float = B_SEAMS[g[0]] + 0.05 * (vn1(Zw * 2.6, 70 + g[0]) - 0.5) * 2.0
		var cx = int(VPX + s * hw(y))
		var r: int = g[2]
		for yy in range(-r, r + 1):
			for xx in range(-r * 2, r * 2 + 1):
				var d = absf(xx) / 2.0 + absf(yy)
				if d <= r:
					P(img, cx + xx, y + yy, "ink" if d > r - 1 else ("white" if yy < 0 else "b3"))
	# 5) beira da ilha à esquerda (e à direita, sob o painel): laje, terra, raízes, vergalhão
	b_cliff(img)
	# 6) pilares diferentes e a viga emendada (madeira da garagem + perfil de aço do centro, com chapa)
	pillar(img, PIL_L.x, PIL_L.y, BEAM_Y, 222, ["br0", "br1", "br2", "br3"], "br2", "br1", 61)
	pillar(img, PIL_R.x, PIL_R.y, BEAM_Y, 222, ["ink", "d1", "d2", "st0"], "st1", "d1", 62)
	for y in range(214, 222):
		for x in range(PIL_R.x - 2, PIL_R.y + 3):
			P(img, x, y, "ink" if (y == 214 or y == 221 or x == PIL_R.x - 2 or x == PIL_R.y + 2) else ("y0" if y == 215 else "br3"))
	beam(img, 146, 328, ["br0", "br1", "br2", "br3"], "br0", 63)
	for x in range(328, 495):
		for y in range(BEAM_Y - 1, BEAM_Y + 9):
			var c = "st2"
			if y == BEAM_Y - 1 or y == BEAM_Y + 8 or x == 494:
				c = "ink"
			elif y == BEAM_Y or y == BEAM_Y + 7:
				c = "st3" if y == BEAM_Y else "st1"
			elif y == BEAM_Y + 1 or y == BEAM_Y + 6:
				c = "st1"
			elif y >= BEAM_Y + 2 and y <= BEAM_Y + 5:
				c = "st0" if x % 24 == 0 else "st1"
			P(img, x, y, c)
	for y in range(BEAM_Y - 3, BEAM_Y + 11):
		for x in range(318, 345):
			var c = "st2"
			if y == BEAM_Y - 3 or y == BEAM_Y + 10 or x == 318 or x == 344:
				c = "ink"
			elif (x - 321) % 5 == 0 and (y == BEAM_Y - 1 or y == BEAM_Y + 8):
				c = "white"
			elif y == BEAM_Y - 2:
				c = "st3"
			P(img, x, y, c)
	for hx in [258, 336]:
		for y in range(BEAM_Y + 11, BEAM_Y + 13):
			P(img, hx - 1, y, "ink")
			P(img, hx + 2, y, "ink")
			P(img, hx, y, "st2")
			P(img, hx + 1, y, "st3")
	# 7) aparelhos, sinal e gente
	var eq = equip("b")
	speed_and_rope(img, eq, false)
	hang_bag(img, eq, ["st3", "st2"])
	floor_items(img, eq)
	return img

func far_island(img: Image, cx: int, cy: int, r: int, what: String) -> void:
	## pedra que boia (cone para baixo) com um pedaço de lugar em cima; tons de longe (névoa)
	for y in range(cy, cy + r + 2):
		var t = float(y - cy) / float(r)
		var half = int(r * (1.0 - t * t) * (0.85 + 0.3 * vn1(y * 0.4, cx)))
		for x in range(cx - half, cx + half + 1):
			var c = "st2" if x < cx + half / 3 else "st1"
			if y == cy:
				c = "st3"
			if x == cx - half or x == cx + half or y == cy + r + 1:
				c = "st1"
			P(img, x, y, c)
	for x in range(cx - r, cx + r + 1):
		P(img, x, cy - 1, "st3")
		P(img, x, cy, "g3")
	match what:
		"car":
			for y in range(cy - 7, cy - 1):
				for x in range(cx - 10, cx + 9):
					var top = y < cy - 4
					if top and (x < cx - 5 or x > cx + 4):
						continue
					P(img, x, y, "b2" if not top else ("b3" if x < cx else "st3"))
			P(img, cx - 6, cy - 1, "st1")
			P(img, cx + 5, cy - 1, "st1")
		"araucaria":
			for y in range(cy - 26, cy):
				P(img, cx + 4, y, "st1")
			for k in 4:
				var yy = cy - 26 + k * 5
				for x in range(cx + 4 - 5 - k, cx + 4 + 6 + k):
					P(img, x, yy, "st1")
					if abs(x - cx - 4) < 3 + k:
						P(img, x, yy - 1, "st1")
			for y in range(cy - 12, cy):
				for x in range(cx - 14, cx - 4):
					var dd = Vector2(x - (cx - 9), y - (cy - 3)).length()
					if dd > 3.5 and dd < 7.0:
						P(img, x, y, "g3")
		"ring":
			for px in [cx - 9, cx + 9]:
				for y in range(cy - 12, cy):
					P(img, px, y, "st1")
			for k in 3:
				for x in range(cx - 9, cx + 10):
					P(img, x, cy - 10 + k * 3, "st3" if k != 1 else "b3")
		"glass":
			for y in range(cy - 16, cy):
				for x in range(cx - 6 + (cy - y) / 3, cx + 6 + (cy - y) / 3):
					P(img, x, y, "b3" if (x + y) % 7 != 0 else "white")
			for y in range(cy - 16, cy):
				P(img, cx - 6 + (cy - y) / 3, y, "st1")
		"lamp":
			for y in range(cy - 12, cy):
				P(img, cx, y, "st1")
			P(img, cx - 1, cy - 13, "st1")
			P(img, cx, cy - 13, "st1")
			P(img, cx + 1, cy - 13, "st1")
			P(img, cx, cy - 12, "white")

func b_wall(img: Image) -> void:
	# garagem x 70..163 | academia 175..261 | templo 262..379 | centro 380..467 | complexo 479..570 | vidro 571..639 (parede lateral)
	for x in range(70, 640):
		if (x >= PIL_L.x and x <= PIL_L.y) or (x >= PIL_R.x and x <= PIL_R.y):
			continue
		var seg = 0
		var top = 0.0
		if x < 164:
			seg = 0
			top = 86.0 + 10.0 * floori(hsh(floori(x / 10.0), 0, 81) * 3.0) + (164 - x) * 0.32
		elif x < 262:
			seg = 1
			top = 58.0 + 10.0 * fbm1(x * 0.11, 82) + 3.0 * hsh(x, 0, 83)
		elif x < 380:
			seg = 2
			top = 42.0 + 6.0 * floori(hsh(floori((x - 262) / 14.0), 0, 84) * 3.0)
		elif x < 468:
			seg = 3
			top = 38.0 + 8.0 * fbm1(x * 0.13, 85) + 2.0 * hsh(x, 0, 86)
		elif x < 571:
			seg = 4
			top = 64.0 + 12.0 * fbm1(x * 0.07, 87)
		else:
			seg = 5
			top = 70.0 + 10.0 * fbm1(x * 0.09, 88)
		var bottom = float(FY)
		if seg == 5:
			bottom = edge_y(x)
		var ti = int(top)
		for y in range(ti, int(bottom)):
			var c = b_wall_px(seg, x, y, ti)
			if c != "":
				P(img, x, y, c)
		# borda quebrada: contorno + o miolo do material
		P(img, x, ti - 1, "ink")
		if seg == 1:
			P(img, x, ti, "r1" if hsh(x, 1, 89) < 0.5 else "br2")
	# janelinha basculante da garagem
	for y in range(124, 146):
		for x in range(94, 130):
			var c = "st1"
			if y == 124 or y == 145 or x == 94 or x == 129:
				c = "ink"
			elif x == 111 or y == 135:
				c = "st1"
			else:
				c = "b3" if (x - y) % 9 > 2 else "white"
			P(img, x, y, c)
	# fita prata atravessando a rachadura da garagem
	for i in 18:
		P(img, 136 + i, 170 + i / 2, "st3")
		P(img, 136 + i, 171 + i / 2, "st2")
	# relógio redondo da academia + rachadura
	for y in range(-8, 9):
		for x in range(-8, 9):
			var d = Vector2(x, y).length()
			if d <= 8.4:
				P(img, 214 + x, 104 + y, "ink" if d > 7.4 else ("g3" if d > 6.4 else "white"))
	for p in line_px(214, 104, 214, 99):
		P(img, p.x, p.y, "ink")
	for p in line_px(214, 104, 218, 106):
		P(img, p.x, p.y, "ink")
	for p in line_px(244, 72, 240, 84) + line_px(240, 84, 245, 96) + line_px(245, 96, 241, 108):
		P(img, p.x, p.y, "g1")
	# arco do templo: aduelas
	for y in range(70, 132):
		for x in range(270, 371):
			var d = Vector2(x - 320.0, (y - 128.0) * 1.0).length()
			if y <= 128 and d >= 38.0 and d < 46.0:
				var ang = atan2(y - 128.0, x - 320.0)
				var k = floori((ang + PI) / (PI / 9.0))
				var c = "g3" if d < 42 else "g2"
				if absf(fmod(ang + PI, PI / 9.0)) < 0.05 or d < 38.8 or d > 45.2:
					c = "ink"
				if k % 2 == 0 and c == "g2":
					c = "g1"
				P(img, x, y, c)
	# relógio de round do centro (3:00)
	for y in range(104, 115):
		for x in range(388, 412):
			P(img, x, y, "ink" if (y == 104 or y == 114 or x == 388 or x == 411) else "d1")
	L.text(img, "3:00", 391, 106, "r2", 1)
	# extintor do centro
	for y in range(176, 194):
		for x in range(448, 454):
			P(img, x, y, "ink" if (x == 448 or x == 453 or y == 176 or y == 193) else ("r3" if x == 449 else "r2"))
	# costuras entre os retalhos: tábuas pregadas (academia|templo) e chapa parafusada (templo|centro)
	for k in 2:
		var y0 = 150 + k * 22
		for i in 26:
			for t in 4:
				P(img, 250 + i, y0 + i / 3 + t, "ink" if t == 0 or t == 3 else ("br3" if t == 1 else "br2"))
		P(img, 253, y0 + 2, "st3")
		P(img, 272, y0 + 8, "st3")
	for y in range(118, 152):
		for x in range(373, 387):
			var c = "st2"
			if y == 118 or y == 151 or x == 373 or x == 386:
				c = "ink"
			elif (y - 121) % 8 == 0 and (x == 376 or x == 383):
				c = "white"
			elif x == 374:
				c = "st3"
			P(img, x, y, c)
	# amarração de corda no topo da emenda do templo
	for y in range(60, 70):
		for x in range(257, 268):
			if posmod(x + y * 2, 5) < 3:
				P(img, x, y, "cream" if posmod(x + y, 3) != 0 else "br3")

func b_wall_px(seg: int, x: int, y: int, ti: int) -> String:
	match seg:
		0:
			# blocos de concreto da garagem, umidade embaixo
			var row = floori((y - 220) / 10.0)
			var off = 10 if row % 2 == 0 else 0
			var bx = posmod(x - 70 + off, 20)
			var by = posmod(y - 220, 10)
			var c = "g1"
			if bx == 0 or by == 0:
				c = "g0"
			elif by == 1 or bx == 1:
				c = "g2"
			if hsh(floori((x + off) / 20.0), row, 91) < 0.25 and c == "g1":
				c = "g2" if bay(x, y) < 0.3 else "g1"
			if y > 196 and bay(x, y) < (y - 196.0) / 30.0 and c != "g0":
				c = "g0"
			if y >= 214:
				c = "d2"
			return c
		1:
			# reboco creme da academia, tinta descascando
			var c = "cream"
			if y < ti + 2:
				c = "g3"
			var pe = fbm2(x / 9.0, y / 7.0, 92)
			if pe > 0.66:
				c = "g3"
				if pe > 0.71:
					c = "g2"
			elif bay(x, y) < 0.08:
				c = "white"
			if y >= 206:
				c = "d2" if y > 208 else "g1"
			return c
		2:
			# pedra antiga do templo (sem musgo verde: líquen claro), arco aberto
			var d = Vector2(x - 320.0, y - 128.0).length()
			if (y > 128 and x >= 282 and x <= 358) or (y <= 128 and d < 38.0):
				return ""
			var row = floori((y - 34) / 12.0)
			var wv = 16 + int(hsh(row, 0, 93) * 8)
			var off = int(hsh(row, 1, 93) * wv)
			var bx = posmod(x - 262 + off, wv)
			var by = posmod(y - 34, 12)
			var c = "g2"
			if bx == 0 or by == 0:
				c = "g0"
			elif by == 1:
				c = "g3"
			elif by == 11 or bx == wv - 1:
				c = "g1"
			elif hsh(x, y, 94) < 0.05:
				c = "g1"
			if fbm2(x / 5.0, y / 5.0, 95) > 0.7 and c == "g2":
				c = "cream"
			return c
		3:
			# centro: bloco branco em cima, azul embaixo
			if y < 150:
				var row = floori((y - 40) / 8.0)
				var off = 8 if row % 2 == 0 else 0
				var bx = posmod(x - 380 + off, 16)
				var by = posmod(y - 40, 8)
				if bx == 0 or by == 0:
					return "g3"
				return "white" if by > 1 else "cream"
			if y < 153:
				return "st2" if y == 151 else "ink"
			var c = "b1"
			if bay(x, y) < 0.12:
				c = "b2"
			if y >= 212:
				c = "b0"
			return c
		4:
			# complexo: concreto liso em placas, ripado de nogueira com filete de ouro
			if y < 156:
				var c = "g3"
				if posmod(x - 479, 46) == 0 or posmod(y - 60, 48) == 0:
					c = "g1"
				elif bay(x, y) < 0.1:
					c = "g2"
				return c
			if y == 156:
				return "ink"
			if y == 157:
				return "y0"
			var c = "br1" if posmod(x, 4) < 2 else "br2"
			if posmod(x, 4) == 3:
				c = "br0"
			return c
		5:
			# parede lateral: pano de vidro do complexo, montantes pretos
			if posmod(x - 571, 22) < 2:
				return "d1"
			var c = "b3" if posmod(x - y, 13) > 2 else "white"
			if bay(x, y) < 0.15:
				c = "st3"
			return c
	return ""

func b_floor(z: int, u: float, Zw: float, jw: float, hwy: float, x: int, y: int) -> String:
	var X = u * 250.0
	match z:
		0:
			# concreto da garagem com junta e mancha de óleo
			var c = "g1" if bay(x, y) < 0.5 + 0.4 * (fbm2(X / 30.0, Zw * 2.0, 101) - 0.5) else "g2"
			if fmod(Zw * 1.1, 1.0) < jw * 1.1 or posmod(int(X), 60) == 0:
				c = "g0"
			if fbm2(X / 16.0 + 3.0, Zw * 3.0, 102) > 0.68:
				c = "d2"
			return c
		1:
			# borracha em xadrez da academia
			var tx = floori(X / 26.0)
			var tz = floori(Zw * 0.8)
			var c = "d2" if (tx + tz) % 2 == 0 else "g0"
			if fmod(Zw * 0.8, 1.0) < jw * 0.8:
				c = "d1"
			return c
		2:
			# tablado de madeira do templo
			var kf = X / 18.0
			var k = floori(kf)
			var fu = kf - k
			var c = pick(["br1", "br2", "br3", "y0"], 0.45 + (vn2(fu * 4.0 + k * 7.0, Zw * 1.3, 103) - 0.5) * 0.6 + (hsh(k, 0, 104) - 0.5) * 0.25, x, y)
			if fu * 18.0 * hwy / 250.0 < 1.0:
				c = "br0"
			return c
		3:
			# emborrachado do centro com tatame vermelho
			var c = "d2" if bay(x, y) < 0.7 else "d1"
			if u > 0.3 and u < 0.56 and Zw > 18.6 and Zw < 23.6:
				c = "r1" if fmod(Zw * 0.7, 1.0) > jw * 0.7 else "r0"
				if bay(x, y) < 0.12:
					c = "r2"
			return c
		4:
			# grafite polido do complexo, reflexo
			var c = "d1"
			if posmod(int(X), 23) < 3 and bay(x, y) < 0.5:
				c = "d2"
			if fmod(Zw * 0.5, 1.0) < jw * 0.5:
				c = "ink"
			return c
	return "g1"

func b_cliff(img: Image) -> void:
	for side in [-1, 1]:
		for i in 80:
			var x: int = (69 - i) if side < 0 else (571 + i)
			if x < 0 or x >= W:
				continue
			var ey = int(edge_y(x))
			var depth = 14 + int(30.0 * fbm1(i * 0.08, 110 + side) * (1.0 - float(i) / 110.0))
			for y in range(ey, mini(ey + depth, H)):
				var dy = y - ey
				var c = "g2"
				if dy == 0:
					c = "ink"
				elif dy < 3:
					c = "g2" if dy == 1 else "g1"
				elif dy == 3:
					c = "ink"
				else:
					c = "br1" if fbm2(x / 5.0, y / 4.0, 111) > 0.45 else "br0"
					if hsh(x, y, 112) < 0.05:
						c = "g1"
				if dy == depth - 1:
					c = "ink"
				P(img, x, y, c)
			# raízes e vergalhões pendurados
			if hsh(x, 0, 113) < 0.08:
				var ln = 6 + int(hsh(x, 1, 113) * 14)
				for k in ln:
					P(img, x + (k / 5) * side, ey + depth + k, "br0" if hsh(x, 2, 113) < 0.6 else "st1")

# ================================================================== CONCEITO C — HORIZONTE DOBRADO
## Céu e chão trocados: a terra fica em cima, de cabeça para baixo (campos, rio, estradas, casas penduradas, fumaça descendo), e o
## céu fica embaixo, cada vez mais fundo. O horizonte se curva. O tablado da escola fica de pé no meio, sem paredes, com guarda-corpo.
## A luz vem do céu de baixo: o que é de baixo (viga, corrimão, beirada do tablado) pega luz.
const LS := 3.0

func hz(x: float) -> float:
	return 116.0 + 32.0 * cos(clampf((x - 320.0) / 380.0, -1.0, 1.0) * PI * 0.5)

const HAZE1 := {"y1": "y2", "y0": "y1", "br3": "cream", "br2": "br3", "br1": "br2", "br0": "br1", "r0": "br1", "r1": "br3",
	"cream": "white", "g3": "cream", "g2": "g3", "b2": "b3", "b3": "st3", "white": "white", "st3": "white", "d2": "g1", "g1": "g2"}

func land_px(X: float, Z: float, pxw: float, x: int, y: int) -> String:
	# rio
	var rx = -240.0 + 170.0 * sin(Z / 520.0) + 70.0 * sin(Z / 190.0 + 1.3)
	var dr = absf(X - rx)
	var rw = 15.0 + Z * 0.004
	if dr < rw:
		if hsh(int(X / 3.0), int(Z / 3.0), 121) < 0.05:
			return "white"
		return "b2" if dr < rw - pxw * 1.5 else "b1"
	if dr < rw + maxf(2.5, pxw * 1.2):
		return "br1"
	# estradas
	var r1 = 110.0 + 50.0 * sin(Z / 410.0)
	if absf(X - r1) < maxf(4.0, pxw * 0.8):
		return "cream" if absf(X - r1) < maxf(2.6, pxw * 0.5) else "g3"
	if fmod(Z, 760.0) < maxf(6.0, pxw * 0.8) and X > rx:
		return "cream"
	# campos
	var Xw = X + 25.0 * sin(Z / 130.0)
	var cx = floori(Xw / 70.0)
	var cz = floori(Z / 55.0)
	var fxx = Xw / 70.0 - cx
	var fzz = Z / 55.0 - cz
	if pxw < 5.0 and (fxx * 70.0 < maxf(1.4, pxw * 1.1) or fzz * 55.0 < maxf(1.4, pxw * 1.1)):
		return "br0" if hsh(cx, cz, 122) < 0.5 else "r0"
	var h = hsh(cx, cz, 123)
	var s = 0
	if h < 0.24:
		s = floori(Z / 4.0) % 2 if pxw < 2.0 else 0
		return ["y0", "br3"][s] if hsh(cx, cz, 124) < 0.5 else ["y1", "y0"][s]
	elif h < 0.42:
		s = floori(Xw / 3.5) % 2 if pxw < 2.0 else 1
		return ["br1", "br2"][s]
	elif h < 0.56:
		return "cream" if bay(x, y) < 0.7 else "g3"
	elif h < 0.7:
		return "br2" if bay(x, y) < 0.6 else "br3"
	elif h < 0.84:
		# pomar: pontos de árvore
		if pxw < 1.6 and posmod(int(Xw / 6.0) + int(Z / 6.0), 2) == 0 and fmod(Xw, 6.0) < 3.5 and fmod(Z, 6.0) < 3.5:
			return "br0"
		return "br2"
	return "br3" if bay(x, y) < 0.5 else "cream"

func concept_c() -> Image:
	var img: Image = L.blank(W, H)
	# 1) céu embaixo: claro junto do horizonte, mais fundo para baixo
	for x in W:
		var h0 = hz(x)
		for y in range(int(h0), H):
			var t = clampf((y - h0) / (330.0 - h0), 0.0, 1.0)
			t = pow(t, 0.8)
			P(img, x, y, pick(["white", "st3", "b3", "b2", "b1"], t + 0.04 * (fbm2(x / 50.0, y / 12.0, 130) - 0.5), x, y))
	# nuvens de cabeça para baixo: topo reto (do lado da terra), barriga para baixo, luz por baixo
	for c in [[64.0, 172.0, 66.0, 30.0], [604.0, 166.0, 60.0, 26.0], [40.0, 262.0, 56.0, 22.0], [210.0, 156.0, 40.0, 7.0], [455.0, 154.0, 56.0, 8.0], [560.0, 252.0, 50.0, 18.0]]:
		cloud_inv(img, c[0], c[1], c[2], c[3])
	# 2) a terra em cima (de cabeça para baixo), com névoa de distância perto do horizonte
	for x in W:
		var h0 = hz(x)
		for y in range(0, int(h0)):
			var dy = h0 - y + 1.5
			var Z = 8000.0 * LS / dy
			var X = (x - VPX) * 40.0 * LS / dy
			var pxw = 40.0 * LS / dy
			var c = land_px(X, Z, pxw, x, y)
			var ht = clampf((log(Z / LS) - log(110.0)) / (log(2600.0) - log(110.0)), 0.0, 1.0)
			var lvl = floori(ht * 2.2 + bay(x, y) - 0.5)
			if lvl >= 1:
				c = HAZE1.get(c, "cream")
			if lvl >= 2:
				c = "white" if (c in ["white", "cream", "y2", "y1", "st3"]) else ("st3" if bay(x, y) < 0.5 else "b3")
			P(img, x, y, c)
		P(img, x, int(h0), "white")
	# casas e árvores penduradas (só as de perto)
	land_things(img)
	# passarinhos voando de cabeça para baixo
	for b in [[520, 118], [529, 122], [538, 116], [512, 124], [150, 130], [158, 127]]:
		P(img, b[0], b[1], "b1")
		P(img, b[0] - 1, b[1] + 1, "b1")
		P(img, b[0] + 1, b[1] + 1, "b1")
	# 3) tablado (tábuas atravessadas) com a beirada aparecendo dos lados
	var WD = ["br0", "br1", "br2", "br3"]
	for y in range(FY, H):
		var hwy = hw(y)
		var Zw = 6200.0 / (y - VPY)
		var jw = 6200.0 / (pow(y - VPY, 2.0) * 0.9)
		for x in W:
			var u = (x - VPX) / hwy
			if absf(u) > 1.0:
				continue
			var X = u * 250.0
			var rf = Zw / 0.9
			var row = floori(rf)
			var off = hsh(row, 0, 131) * 60.0
			var sg = floori((X + off) / 64.0)
			var t = 0.48 + (hsh(row, sg, 132) - 0.5) * 0.3 + (vn2(X / 9.0, rf * 3.0, 133) - 0.5) * 0.35
			t += 0.12 * (1.0 - smoothstep(0.0, 0.6, absf(u)))
			var c = pick(WD, t, x, y)
			if rf - row < jw:
				c = "br0"
			elif fmod(X + off + 6400.0, 64.0) < 64.0 * 250.0 / (hwy * 64.0) * 1.0:
				c = "br0"
			P(img, x, y, c)
	# beirada (grossura do tablado) e cordas penduradas
	for side in [-1, 1]:
		for i in 75:
			var x: int = (69 - i) if side < 0 else (571 + i)
			if x < 0 or x >= W:
				continue
			var ey = int(edge_y(x))
			for dy in 8:
				var c = "br1"
				if dy == 0 or dy == 7:
					c = "ink"
				elif dy == 6:
					c = "b3"
				elif dy == 5:
					c = "br2"
				elif posmod(x, 9) == 0:
					c = "br0"
				P(img, x, ey + dy, c)
			if posmod(i, 23) == 11:
				var ln = 10 + int(hsh(x, 0, 134) * 16)
				for k in ln:
					P(img, x, ey + 8 + k, "br3" if k % 3 != 0 else "cream")
				P(img, x - 1, ey + 8 + ln, "cream")
				P(img, x + 1, ey + 8 + ln, "cream")
	# 4) guarda-corpo do fundo e dos lados (luz por baixo)
	rail_c(img)
	# 5) pilares e viga (madeira escura com luz do céu por baixo)
	pillar(img, PIL_L.x, PIL_L.y, BEAM_Y, 222, ["br0", "br1", "br2", "br3"], "b3", "br0", 141)
	pillar(img, PIL_R.x, PIL_R.y, BEAM_Y, 222, ["br0", "br1", "br2", "br3"], "br0", "b3", 142)
	beam(img, 146, 494, ["br0", "br0", "br1", "br2"], "b3", 143)
	# 6) aparelhos, sinal e gente
	var eq = equip("c")
	speed_and_rope(img, eq, true, ["br0", "br0", "br1"])
	hang_bag(img, eq)
	floor_items(img, eq)
	return img

func cloud_inv(img: Image, cx: float, ty: float, rw: float, depth: float) -> void:
	for x in range(int(cx - rw - 2), int(cx + rw + 3)):
		var t = (x - cx) / rw
		if absf(t) >= 1.0:
			continue
		var bot = ty + depth * sqrt(1.0 - t * t) * (0.7 + 0.5 * fbm1(x * 0.09, int(cx)))
		var topy = ty + 2.0 * (vn1(x * 0.2, int(cx) + 1) - 0.5)
		for y in range(int(topy), int(bot) + 1):
			var k = (y - topy) / maxf(bot - topy, 1.0)
			var c = pick(["st3", "white", "white"], k * 1.2, x, y)
			if y >= int(bot) - 1:
				c = "white"
			if y == int(topy):
				c = "st3"
			P(img, x, y, c)

func land_things(img: Image) -> void:
	## casas (telhado para baixo, fumaça descendo) e árvores penduradas, nas células de perto
	var things = []
	for cz in range(0, 30):
		for cx in range(-22, 23):
			var h = hsh(cx, cz, 123)
			var hh = hsh(cx, cz, 150)
			var Z = (cz + 0.5) * 55.0
			var X = (cx + 0.5) * 70.0 - 25.0 * sin(Z / 130.0)
			if Z < 50.0:
				continue
			var kind = ""
			if h >= 0.84 and hh < 0.45:
				kind = "house"
			elif hh < 0.16:
				kind = "tree"
			if kind == "":
				continue
			things.append([Z, X, kind, cx, cz])
	things.sort_custom(func(a, b): return a[0] > b[0])
	for t in things:
		var Z: float = t[0]
		var X: float = t[1]
		var dy = 8000.0 * LS / Z
		var x = int(VPX + X * dy / (40.0 * LS))
		if x < -20 or x > W + 20:
			continue
		var y = int(hz(x) - dy + 1.5)
		var s = dy / (40.0 * LS) * 2.2
		if t[2] == "house" and (s < 0.5 or s > 1.35):
			continue
		if t[2] == "tree" and (s < 0.35 or s > 1.6):
			continue
		if t[2] == "house":
			house_inv(img, x, y, s, t[3], t[4])
		else:
			tree_inv(img, x, y, s, t[3])

func house_inv(img: Image, x: int, y: int, s: float, cx: int, cz: int) -> void:
	var w = maxi(int(12.0 * s), 3)
	var hh = maxi(int(7.0 * s), 2)
	var rh = maxi(int(5.0 * s), 1)
	var ol = w >= 7
	# parede (presa na terra em cima), telhado embaixo
	for yy in range(y, y + hh):
		for xx in range(x - w / 2, x + w / 2 + 1):
			var c = "white" if xx < x + w / 4 else "cream"
			if ol and (xx == x - w / 2 or xx == x + w / 2):
				c = "ink"
			P(img, xx, yy, c)
	if w >= 9:
		var wx = x - w / 4
		P(img, wx, y + hh / 2, "b1")
		P(img, wx + 1, y + hh / 2, "b1")
		P(img, x + w / 4, y + hh / 2, "br1")
	for k in rh + 1:
		var half = int((w / 2 + 1) * (1.0 - float(k) / (rh + 1)))
		for xx in range(x - half, x + half + 1):
			var c = "r1" if xx > x else "r2"
			if ol and (absi(xx - x) == half or k == 0):
				c = "ink" if k > 0 or absi(xx - x) == half else c
			P(img, xx, y + hh + k, c)
	# chaminé e fumaça descendo
	if w >= 8:
		var chx = x + w / 3
		for k in maxi(int(3.0 * s), 1):
			P(img, chx, y + hh + k, "g1")
		for k in int(14.0 * s):
			var sx = chx + int(2.0 * sin(k * 0.5))
			var yy = y + hh + int(3.0 * s) + k
			if bay(sx, yy) < 0.75 - float(k) / (14.0 * s):
				P(img, sx, yy, "white")
				P(img, sx + 1, yy, "st3")

func tree_inv(img: Image, x: int, y: int, s: float, seed: int) -> void:
	var r = maxf(4.0 * s, 1.0)
	var trunk = maxi(int(3.0 * s), 1)
	for k in trunk:
		P(img, x, y + k, "br0")
	var cy = y + trunk + r
	var cols = ["br1", "br2", "y0"] if hsh(seed, 0, 151) < 0.5 else ["r0", "br1", "br3"]
	for yy in range(int(cy - r) - 1, int(cy + r) + 2):
		for xx in range(int(x - r) - 1, int(x + r) + 2):
			var d = Vector2(xx - x, (yy - cy) * 1.1).length()
			if d <= r:
				var c: String = cols[1]
				if yy > cy + r * 0.3:
					c = cols[2]
				if yy < cy - r * 0.4:
					c = cols[0]
				if r >= 4.0 and d > r - 1.0:
					c = "ink"
				P(img, xx, yy, c)

func rail_c(img: Image) -> void:
	var posts = [72, 116, 214, 252, 392, 430, 524, 568]
	# corrimão de cima e travessa do meio, de x 70 a 570
	for x in range(70, 571):
		if (x >= PIL_L.x and x <= PIL_L.y) or (x >= PIL_R.x and x <= PIL_R.y):
			continue
		for yy in [[192, ["ink", "br2", "br1", "b3", "ink"]], [205, ["ink", "br1", "b3", "ink"]]]:
			var cs: Array = yy[1]
			for k in cs.size():
				P(img, x, yy[0] + k, cs[k])
	for px in posts:
		for y in range(191, FY + 1):
			for x in range(px - 2, px + 2):
				var c = "br1"
				if x == px - 2 or x == px + 1:
					c = "ink"
				elif x == px - 1:
					c = "br2"
				if y == 191:
					c = "ink"
				P(img, x, y, c)
	# lados: postes em perspectiva ao longo da beirada
	for side in [-1, 1]:
		var pts = []
		for yy in [236, 258, 284, 314]:
			var x = int(VPX + side * (hw(yy) - 4.0))
			var ht = int(29.0 * (yy - VPY) / 248.0)
			pts.append([x, yy, ht])
		pts.push_front([70 if side < 0 else 570, FY, 29])
		for i in pts.size() - 1:
			var a: Array = pts[i]
			var b: Array = pts[i + 1]
			for p in line_px(a[0], a[1] - a[2], b[0], b[1] - b[2]):
				P(img, p.x, p.y - 1, "ink")
				P(img, p.x, p.y, "br2")
				P(img, p.x, p.y + 1, "b3")
				P(img, p.x, p.y + 2, "ink")
		for p in pts:
			var wdt = maxi(4, int(4.0 * (p[1] - VPY) / 248.0))
			for y in range(p[1] - p[2], p[1] + 1):
				for x in range(p[0] - wdt / 2, p[0] + wdt / 2):
					var c = "br1"
					if x == p[0] - wdt / 2 or x == p[0] + wdt / 2 - 1 or y == p[1] - p[2]:
						c = "ink"
					elif x == p[0] - wdt / 2 + 1:
						c = "br2"
					P(img, x, y, c)

# ================================================================== HUD aproximado e pranchas
func hud_strip(im: Image) -> void:
	## HUD aproximado (o de verdade é do UI/UX)
	L.R(im, 0, 0, 640, 18, "d1")
	L.text(im, "TREINO 2,4QA  +61T/S   $ 9,8T", 6, 5, "gr3", 1)
	L.text_right(im, "DOJO NO FIM DA REALIDADE: TREINO X32", 634, 5, "y1", 1)
	L.R(im, 0, 330, 640, 30, "d1")
	L.R(im, 0, 330, 640, 1, "d2")
	for i in 4:
		L.button(im, 92 + i * 92, 336, 86, 18, "r1" if i == 0 else "d2", ["SACO", "ESTEIRA", "CORDA", "PERA"][i])
	L.button(im, 510, 334, 100, 22, "r2", "PASSAR O POSTO")

func label(img: Image, s: String, x: int, y: int, c := "white", scale := 1) -> void:
	L.text(img, s, x, y, c, scale, "ink")

const TITLES := {"a": "A - PÁGINA EM BRANCO (RECOMENDADO)", "b": "B - ILHA DOS LUGARES", "c": "C - HORIZONTE DOBRADO"}
const NOTES := {
	"a": [
		"A SALA DE MADEIRA DA ESCOLA DE PÉ NUM VAZIO CLARO DE PAPEL.",
		"PERTO DO TREINO TUDO ESTÁ DESENHADO E PINTADO; PARA AS",
		"BORDAS O DESENHO FICA INACABADO: AGUADA, SÓ O LÁPIS, AS",
		"LINHAS DE CONSTRUÇÃO, PAPEL. COLINAS DE PAPEL RASGADO.",
		"",
		"+ NADA NO JOGO É CLARO ASSIM: É O LOCAL MAIS DIFERENTE.",
		"+ CALMO: O FUNDO NÃO DISPUTA O CLIQUE; O LUTADOR (CONTORNO",
		"  ESCURO) LÊ MELHOR AQUI DO QUE EM QUALQUER OUTRO LOCAL.",
		"+ A RACHADURA DO CRÍTICO VIRA RASGO NO PAPEL (FÁCIL DE LER).",
		"+ O SINAL É A ÚNICA COISA ACABADA NO CANTO INACABADO.",
		"- PRECISA DE 1 RAMPA NOVA (PÉROLA, 4 CORES).",
		"- A TELA CLARA PEDE CUIDADO COM NÚMEROS BRANCOS (CONTORNO).",
		"- A VISTA É POÉTICA, NÃO GRANDIOSA COMO O TEMPLO.",
	],
	"b": [
		"A SALA MONTADA COM PEDAÇOS DOS 5 LOCAIS: GARAGEM, ACADEMIA,",
		"TEMPLO, CENTRO E COMPLEXO, COSTURADOS COM TÁBUA, CHAPA,",
		"CORDA E FITA, NUMA ILHA QUE BOIA NUM CÉU CALMO. OUTROS",
		"PEDAÇOS BOIAM LONGE. PELAS FRESTAS DO CHÃO, O CÉU EMBAIXO.",
		"",
		"+ CONTA A CARREIRA INTEIRA NUMA IMAGEM (EMOCIONA).",
		"+ ZERO COR NOVA; OS MATERIAIS JÁ EXISTEM.",
		"+ O ARCO DO TEMPLO EMOLDURA O SACO CONTRA O CÉU.",
		"- É O MAIS CHEIO: DISPUTA O OLHO COM O CLIQUE.",
		"- OLHA PARA TRÁS (MEMÓRIA), NÃO PARA O FIM DA REALIDADE.",
		"- PARECE MONTAGEM SE NÃO FOR PINTADO À MÃO COM CUIDADO.",
		"- O SINAL SE PERDE NO MEIO DE TANTA COISA.",
	],
	"c": [
		"CÉU E CHÃO TROCADOS: A TERRA FICA EM CIMA, DE CABEÇA PARA",
		"BAIXO (CAMPOS, RIO, ESTRADAS, CASAS PENDURADAS, FUMAÇA",
		"DESCENDO) E O CÉU FICA EMBAIXO. O HORIZONTE SE CURVA. O",
		"TABLADO FICA DE PÉ NO MEIO; A LUZ VEM DO CÉU DE BAIXO.",
		"",
		"+ O MAIS IMPACTANTE NA 1A OLHADA (ONDE A GENTE VEIO PARAR?).",
		"+ ZERO COR NOVA; TERRA QUENTE CONTRA CÉU FRIO, SEM VERDE.",
		"+ ATRÁS DO SACO SÓ CÉU CLARO E O CORRIMÃO: ALVO LIMPO.",
		"- A TERRA EM CIMA É A PARTE MAIS CARA DE PINTAR À MÃO.",
		"- PERTO DEMAIS DO TEMPLO NA IDEIA DE DE VISTA.",
		"- CAMPOS EM CIMA PODEM CANSAR O OLHO SE FOREM MUITO VIVOS.",
	],
}

func make_board(sc: Dictionary) -> void:
	var BW = 3 * 640 + 4 * 16
	var y1 = 56
	var BH = y1 + 360 + 44 + 3 * (720 + 48) + 16
	var b: Image = L.blank(BW, BH)
	L.R(b, 0, 0, BW, BH, "ink")
	L.text(b, "FASE 10F - DOJO NO FIM DA REALIDADE: 3 CONCEITOS PARA O DONO ESCOLHER", 16, 10, "y1", 2, "d1")
	label(b, "MESMA CÂMERA DOS OUTROS LOCAIS (CHÃO, VIGA, GANCHOS, SACO 336,183, LUTADOR 303,272). APARELHOS EM VERSÃO DO DOJO: REFORÇO, RACHADURA COSTURADA E REMENDO. O SINAL DO ÚLTIMO DESAFIO FICA NO FUNDO À ESQUERDA, PEQUENO.", 16, 34, "cream")
	var i = 0
	for k in ["a", "b", "c"]:
		var x = 16 + i * 656
		blend(b, sc[k], x, y1)
		label(b, TITLES[k], x, y1 + 366, "y1")
		i += 1
	label(b, "1X, SEM HUD (COMO SAI NO JOGO, ANTES DA INTERFACE).", 16, y1 + 380, "g3")
	var yy = y1 + 360 + 44
	for k in ["a", "b", "c"]:
		label(b, TITLES[k] + " - 2X COM HUD APROXIMADO", 16, yy, "y1", 2)
		blend(b, scaled(sc[k + "_hud"], 2), 16, yy + 20)
		var ny = yy + 30
		for line in NOTES[k]:
			var c = "cream"
			if line.begins_with("+"):
				c = "y2"
			elif line.begins_with("-"):
				c = "r3"
			elif line.begins_with("  "):
				c = "y2"
			label(b, line, 1312, ny, c, 2)
			ny += 20
		yy += 720 + 48
	b.save_png(MOCK + "fase10f_dojo_conceitos.png")

func make_sign_sheet(sc: Dictionary) -> void:
	var r = Rect2i(P_SIGN.x - 14, P_SIGN.y - 12, 72, 52)
	var z = 4
	var b: Image = L.blank(3 * (r.size.x * z + 16) + 16, r.size.y * z + 56)
	L.R(b, 0, 0, b.get_width(), b.get_height(), "ink")
	label(b, "O SINAL DO ÚLTIMO DESAFIO (F4), 4X: LUGAR DE TREINO VAZIO, GASTO, MARCAS RECENTES. SEM COR DA ESCOLA, SEM LUVA, FAIXA, NOME OU ROSTO.", 16, 8, "y1")
	var i = 0
	for k in ["a", "b", "c"]:
		var crop: Image = (sc[k] as Image).get_region(r)
		var x = 16 + i * (r.size.x * z + 16)
		blend(b, scaled(crop, z), x, 24)
		label(b, TITLES[k], x, 30 + r.size.y * z, "cream")
		i += 1
	b.save_png(MOCK + "fase10f_dojo_sinal_x4.png")
