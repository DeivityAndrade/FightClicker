extends SceneTree
## Fase 10f (Diretor de Arte): ARTE FINAL do DOJO NO FIM DA REALIDADE (conceito A "Página em branco"; amostra aprovada pelo dono
## em 2026-12-15: aqui é só acabamento, a cara não muda). PLACEHOLDER gerado por código, 100% original.
## O desenho da sala é o mesmo da amostra (tools/art/make_amostra_fase10f_dojo.gd, copiado aqui para o script rodar sozinho).
##
## Rodar de uma pasta temporária com project.godot vazio, sem nada em segundo plano:
##   godot --headless --path <tmp> --script <repo>/tools/art/make_arte_fase10f_dojo.gd -- <repo> [--no-assets]
## --no-assets: só as pranchas de conferência (não grava em assets/ nem o registro).
##
## Grava:
##   assets/sprites/dojo/        dojo_bg, dojo_sign (2 quadros), dojo_compass_idle/draw/ring, card_dojo_compass, dojo_tear (4 quadros)
##   assets/sprites/equipment/   37 folhas *_dojo (mesmos ids, quadros, fps e pivôs das *_temple; o movimento vem das folhas originais)
##   assets/sprites/ui/icon_dojo_compass.png, assets/sprites/menu/menu_parede_dojo.png
##   tools/art/fase10f_dojo_sprites.json (registro para o manifest; o manifest é do UI/UX)
##   docs/arte/mockups/fase10f_dojo_final(.png/_x2), fase10f_dojo_aparelhos_final.png
## Paleta: 45 cores + rampa pérola (pe0..pe3). Sem modulate.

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

func label(img: Image, s: String, x: int, y: int, c := "white", scale := 1) -> void:
	L.text(img, s, x, y, c, scale, "ink")


# ================================================================== AMOSTRA — PÁGINA EM BRANCO (o dono escolheu o A em 2026-12-15)
const P_TREAD2 := Vector2i(486, 324)
const P_DUMMY2 := Vector2i(178, 318)
const P_COMP := Vector2i(414, 241)   # pé da agulha do compasso (gerador)
const HZ := 204

var PAINT := PackedByteArray()   # 1 = madeira pintada (parede/chão)
var HALO := PackedFloat32Array() # sombra suave da pintura no papel

# ------------------------------------------------------------------ lápis
## traço de lápis com pressão (escuro/médio/claro), falhas onde o lápis levantou e passada além da quina (overshoot)
func pencil(img: Image, x0: int, y0: int, x1: int, y1: int, seed: int, base := 0.6, cols := ["g1", "g2", "g3"], over := 0, on_paint := false) -> void:
	var d = Vector2(x1 - x0, y1 - y0)
	var n = maxf(d.length(), 1.0)
	var dir = d / n
	var a = Vector2(x0, y0) - dir * over
	var b = Vector2(x1, y1) + dir * over
	var pts = line_px(int(a.x), int(a.y), int(b.x), int(b.y))
	var tot = pts.size()
	for i in tot:
		var p: Vector2i = pts[i]
		if not inside(p.x, p.y):
			continue
		if not on_paint and PAINT.size() > 0 and PAINT[p.x + p.y * W] == 1:
			continue
		var t = float(i) / maxf(tot - 1, 1)
		var pr = base + 0.42 * (vn1(i * 0.09, seed) - 0.5) * 2.0
		pr *= 0.65 + 0.35 * sin(clampf(t, 0.0, 1.0) * PI)   # o lápis entra e sai leve
		if over > 0 and (i < over or i > tot - over):
			pr *= 0.55
		if vn1(i * 0.21, seed + 7) < 0.13:
			continue   # lápis levantou
		var c = ""
		if pr > 0.66:
			c = cols[0]
		elif pr > 0.4:
			c = cols[1]
		elif pr > 0.2:
			c = cols[2]
		if c != "":
			P(img, p.x, p.y, c)

func pencil_poly(img: Image, pts: Array, seed: int, base := 0.6, cols := ["g1", "g2", "g3"]) -> void:
	for i in pts.size() - 1:
		pencil(img, pts[i].x, pts[i].y, pts[i + 1].x, pts[i + 1].y, seed + i * 3, base, cols)

func hatch(img: Image, r: Rect2i, step: int, c: String, dens: float, seed: int, dir := 1) -> void:
	## hachura solta: riscos diagonais curtos, com falhas
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			if posmod(x * dir + y, step) != 0:
				continue
			if vn2(x * 0.15, y * 0.15, seed) * 1.4 - 0.2 < 1.0 - dens:
				continue
			if inside(x, y) and (PAINT.size() == 0 or PAINT[x + y * W] == 0):
				P(img, x, y, c)

# ------------------------------------------------------------------ pintura (onde a aguada chegou)
func wall_s(x: int, y: int) -> float:
	var f = 1.0 - pow((x - 322.0) / 176.0, 2.0) - pow((y - 150.0) / 124.0, 2.0) + 0.3 * (fbm2(x / 24.0, y / 18.0, 201) - 0.5)
	f += 0.13 * (vn1(x * 0.3, 205) * 2.0 - 1.0) + 0.05 * (vn1(x * 1.3, 206) * 2.0 - 1.0)   # pinceladas verticais
	return f

func floor_s(u: float, y: int, k: int, fu: float, Zw: float) -> float:
	var f = 1.0 - pow(u / 0.6, 2.0) + 0.42 * clampf((y - 222.0) / 100.0, 0.0, 1.0) + 0.35 * (fbm2(u * 8.0, y / 14.0, 202) - 0.5)
	f += 0.22 * (hsh(k, 0, 208) * 2.0 - 1.0) + 0.1 * (vn1(Zw * 1.6 + k * 7.0, 209) * 2.0 - 1.0)   # pinceladas ao longo da tábua
	return f

func dry_ok(s: float, n: float) -> bool:
	## pincel seco na ponta da pincelada: falhas em riscos
	if s >= 0.1:
		return true
	if s <= 0.0:
		return false
	return n > 0.55 - s * 4.5

func build_masks() -> void:
	PAINT.resize(W * H)
	PAINT.fill(0)
	for x in range(64, 577):
		if (x >= PIL_L.x and x <= PIL_L.y) or (x >= PIL_R.x and x <= PIL_R.y):
			continue
		for y in range(BEAM_Y + 9, FY):
			var s = wall_s(x, y)
			if dry_ok(s, vn2(x * 0.9, y * 0.12, 207)):
				PAINT[x + y * W] = 1
	for y in range(FY, H):
		var hwy = hw(y)
		var Zw = 6200.0 / (y - VPY)
		for x in W:
			var u = (x - VPX) / hwy
			if absf(u) > 1.0:
				continue
			var kf = (u * 250.0 + 11.0) / 22.0
			var k = floori(kf)
			var s = floor_s(u, y, k, kf - k, Zw)
			if dry_ok(s, vn2((kf - k) * 4.0 + k * 5.0, Zw * 3.0, 210)):
				PAINT[x + y * W] = 1
	# sombra suave da pintura no papel (borra a máscara, raio 6)
	var tmp = PackedFloat32Array()
	tmp.resize(W * H)
	HALO.resize(W * H)
	var rr = 6
	for y in H:
		var acc = 0.0
		for x in range(-rr, W + rr):
			if x + rr < W:
				acc += PAINT[(x + rr) + y * W]
			if x - rr - 1 >= 0:
				acc -= PAINT[(x - rr - 1) + y * W]
			if x >= 0 and x < W:
				tmp[x + y * W] = acc / (2 * rr + 1)
	for x in W:
		var acc = 0.0
		for y in range(-rr, H + rr):
			if y + rr < H:
				acc += tmp[x + (y + rr) * W]
			if y - rr - 1 >= 0:
				acc -= tmp[x + (y - rr - 1) * W]
			if y >= 0 and y < H:
				HALO[x + y * W] = acc / (2 * rr + 1)

func painted(x: int, y: int) -> bool:
	return inside(x, y) and PAINT[x + y * W] == 1

# ------------------------------------------------------------------ a cena
func amostra(eq: Dictionary, people: bool, gen: bool) -> Image:
	var img: Image = L.blank(W, H)
	build_masks()
	# 1) papel: luz sem fonte; o chão da página (abaixo do horizonte) um tom abaixo do céu
	for y in H:
		for x in W:
			var v = 0.92 - 0.5 * pow(absf(x - 320.0) / 340.0, 2.0) - 0.3 * pow(absf(y - 150.0) / 230.0, 2.0)
			if y > HZ:
				v -= 0.22 * smoothstep(float(HZ), 300.0, float(y))
			P(img, x, y, pick(["pe1", "pe2", "pe3"], v, x, y))
	for y in H:
		for x in W:
			var hh = hsh(x, y, 7)
			if hh < 0.005:
				sh(img, x, y, -1)
			elif hh < 0.007:
				sh(img, x, y, 1)
	for i in 160:
		var x = int(hsh(i, 1, 8) * W)
		var y = int(hsh(i, 2, 8) * H)
		var dx = 1 if hsh(i, 3, 8) < 0.5 else -1
		for k in 2 + int(hsh(i, 4, 8) * 4):
			sh(img, x + k * dx, y + (k + i) % 2, -1)
	# sombra suave da madeira pintada no papel
	for y in H:
		for x in W:
			var hv = HALO[x + y * W]
			if PAINT[x + y * W] == 0 and hv > 0.02:
				if hv * 2.6 > bay(x, y):
					sh(img, x, y, -1)
	# 2) serras a lápis azul, em 3 camadas, com hachura; nuvens só em contorno; horizonte
	sierra(img)
	cloud_sketch(img, 70, 74, 64, 301)
	cloud_sketch(img, 566, 58, 54, 302)
	cloud_sketch(img, 128, 118, 30, 303)
	for b in [[96, 100], [104, 96], [542, 108]]:
		pencil(img, b[0] - 3, b[1] - 2, b[0], b[1], 311, 0.7)
		pencil(img, b[0], b[1], b[0] + 3, b[1] - 2, 312, 0.7)
	# 3) construção em azul: linhas de fuga até o ponto de fuga (acima da tela), grade do chão da página, quinas e paredes laterais
	for tx in [-420, -230, -90, 70, 570, 730, 870, 1060]:
		pencil(img, int(VPX), int(VPY), tx, 400, 320 + tx, 0.45, ["b2", "b3", "pe0"])
	for uu in [-2.6, -2.0, -1.55, 1.55, 2.0, 2.6]:
		pencil(img, int(VPX + uu * hw(HZ)), HZ, int(VPX + uu * hw(H)), H, 340 + int(uu * 10), 0.4, ["b3", "b3", "pe0"])
	for zy in [214, 232, 256, 288, 330]:
		pencil(img, 0, zy, 640, zy, 350 + zy, 0.38, ["b3", "b3", "pe0"])
	pencil(img, 0, HZ, 640, HZ, 360, 0.62, ["b2", "b3", "b3"])
	# marca do ponto de fuga e da linha do horizonte nas margens (como o desenhista anota)
	for m in [[8, HZ], [632, HZ]]:
		pencil(img, m[0] - 4, m[1] - 4, m[0] + 4, m[1] + 4, 370, 0.8, ["b2", "b2", "b3"])
		pencil(img, m[0] - 4, m[1] + 4, m[0] + 4, m[1] - 4, 371, 0.8, ["b2", "b2", "b3"])
	# 4) paredes laterais e quinas que nunca foram pintadas: só o grafite
	for side in [-1, 1]:
		var cx = 70 if side < 0 else 570
		var ex = 0 if side < 0 else 639
		var ty0 = BEAM_Y + 9
		var ty1 = int(-28.0 + (ty0 + 28.0) * absf(320.0 - ex) / 250.0)
		pencil(img, cx, ty0 - 4, cx, FY + 3, 400 + side, 0.62, ["g1", "g2", "g3"], 3)
		pencil(img, cx, ty0, ex, ty1, 402 + side, 0.5, ["g2", "g2", "g3"], 4)
		for bx in [16, 34, 52]:
			var xx = cx + side * (-bx)
			xx = cx - side * bx
			var yt = int(-28.0 + (ty0 + 28.0) * absf(320.0 - xx) / 250.0)
			pencil(img, xx, yt, xx, int(edge_y(xx)), 404 + bx + side, 0.36, ["g2", "g3", "g3"])
	# 5) parede: tábuas a lápis inteiras + aguada de madeira com luz quente no meio
	for bi in range(-1, 40):
		var x = 70 + bi * 13
		if x < 64 or x > 576:
			continue
		if (x >= PIL_L.x - 1 and x <= PIL_L.y + 1) or (x >= PIL_R.x - 1 and x <= PIL_R.y + 1):
			continue
		var fade = clampf(1.0 - (absf(x - 320.0) - 150.0) / 120.0, 0.15, 1.0)
		if absf(x - 320.0) > 190.0 and posmod(bi, 2) == 1:
			continue
		pencil(img, x, BEAM_Y + 9, x, FY, 500 + bi, 0.62 * fade, ["g1", "g2", "g3"], 2)
	pencil(img, 64, 208, 576, 208, 541, 0.5, ["g2", "g2", "g3"])
	pencil(img, 64, FY, 576, FY, 542, 0.66, ["g1", "g2", "g3"], 6)
	# sombra do canto, hachurada, nas alas
	hatch(img, Rect2i(74, 60, 80, 150), 4, "g3", 0.35, 551, 1)
	hatch(img, Rect2i(486, 60, 80, 150), 4, "g3", 0.35, 552, -1)
	hatch(img, Rect2i(80, 150, 70, 58), 4, "g2", 0.25, 553, -1)
	var WALLW = ["br1", "br2", "br3", "cream"]
	for x in range(64, 577):
		for y in range(BEAM_Y + 9, FY):
			if not painted(x, y):
				continue
			var bi = floori((x - 70) / 13.0)
			var bx = posmod(x - 70, 13)
			var dl = Vector2(x - 322.0, (y - 138.0) * 1.3).length()
			var tone = 0.48 + (hsh(bi, 0, 22) - 0.5) * 0.22 + (vn2(bx * 0.3 + bi * 3.0, y * 0.05, 23) - 0.5) * 0.24
			tone += 0.26 * (1.0 - clampf(dl / 190.0, 0.0, 1.0)) - 0.1
			tone += 0.06 * (vn1(x * 0.3, 205) - 0.5)
			var c = pick(WALLW, tone, x, y)
			if bx == 0:
				c = "br1"
			elif bx == 1 and tone > 0.5:
				c = "cream"
			elif bx == 12:
				c = "br2" if tone > 0.45 else "br1"
			if y >= 208:
				c = "br3" if y == 208 else ("br0" if y == 219 else ("br1" if y >= 214 else "br2"))
			# borda da aguada: o pigmento junta na beira (linha de maré), com falhas
			if not painted(x - 1, y) or not painted(x + 1, y) or not painted(x, y - 1) or not painted(x, y + 1):
				if hsh(x, y, 560) < 0.75:
					c = "br1" if hsh(x, y, 561) < 0.5 else "br2"
			P(img, x, y, c)
	# nós da madeira
	for bi in range(8, 32):
		var kx = 70 + bi * 13 + 6
		var ky = int(70 + hsh(bi, 4, 25) * 120)
		if hsh(bi, 3, 25) < 0.4 and painted(kx, ky) and painted(kx, ky + 3) and ky < 200:
			for p in [Vector2i(0, 0), Vector2i(-1, 1), Vector2i(1, 1), Vector2i(0, 2), Vector2i(0, -1), Vector2i(0, 3)]:
				P(img, kx + p.x, ky + p.y, "br1")
			P(img, kx, ky + 1, "br2")
	# 6) chão: tábuas a lápis + aguada com poça de luz quente onde se treina
	for k in range(-24, 25):
		var u = (k * 22.0 - 11.0) / 250.0
		if absf(u) > 1.0:
			continue
		var x0 = int(VPX + u * hw(FY))
		var x1 = int(VPX + u * hw(H))
		pencil(img, x0, FY, x1, H, 600 + k, 0.55 * clampf(1.3 - absf(u), 0.3, 1.0), ["g1", "g2", "g3"], 0)
		for sg in range(8, 14):
			var Zw = 2.2 * (sg - hsh(k, 0, 3) * 1.7)
			var yy = int(6200.0 / Zw + VPY)
			if yy <= FY or yy >= H:
				continue
			var ua = (k * 22.0 - 11.0) / 250.0
			var ub = (k * 22.0 + 11.0) / 250.0
			pencil(img, int(VPX + ua * hw(yy)), yy, int(VPX + ub * hw(yy)), yy, 640 + k * 7 + sg, 0.42, ["g2", "g2", "g3"])
	for side in [-1, 1]:
		pencil(img, int(VPX + side * 250), FY, int(VPX + side * hw(H)), H, 690 + side, 0.66, ["g1", "g2", "g3"], 5)
	var WOOD = ["br0", "br1", "br2", "br3", "cream"]
	for y in range(FY, H):
		var hwy = hw(y)
		var Zw = 6200.0 / (y - VPY)
		var jw = 6200.0 / (pow(y - VPY, 2.0) * 2.2)
		var ppx = 22.0 * hwy / 250.0
		for x in W:
			if not painted(x, y):
				continue
			var u = (x - VPX) / hwy
			var X = u * 250.0
			var kf = (X + 11.0) / 22.0
			var k = floori(kf)
			var fu = kf - k
			var sf = Zw / 2.2 + hsh(k, 0, 3) * 1.7
			var seg = floori(sf)
			var fz = sf - seg
			var dl = Vector2(x - 316.0, (y - 274.0) * 2.4).length()
			var tone = 0.42 + (hsh(k, seg, 5) - 0.5) * 0.2 + (vn2(fu * 2.5 + k * 13.0, Zw * 0.8, 9) - 0.5) * 0.2
			tone += 0.25 * (1.0 - clampf(dl / 200.0, 0.0, 1.0))
			if y < 226:
				tone -= 0.05 * (226.0 - y)
			var c = pick(WOOD, tone, x, y)
			if fu * ppx < 1.0 or fz < jw:
				c = "br1"
			elif fu * ppx < 2.0 and tone > 0.5:
				c = "br3"
			if not painted(x - 1, y) or not painted(x + 1, y) or not painted(x, y - 1) or not painted(x, y + 1):
				if hsh(x, y, 570) < 0.75:
					c = "br1" if hsh(x, y, 571) < 0.5 else "br2"
			P(img, x, y, c)
	# 7) respingos de tinta perto da beira
	splatter(img)
	# 8) coisas desenhadas que ainda não foram pintadas (alas)
	sketch_props(img)
	# 9) papéis soltos e aparas boiando, com sombra leve no papel
	for s in [[30, 78, 11, 7, 1], [118, 44, 7, 5, -1], [44, 160, 6, 4, 1], [566, 40, 10, 6, -1], [606, 120, 7, 5, 1], [526, 168, 6, 4, 1]]:
		float_shadow(img, s[0] + s[2] / 2, s[1] + 14, s[2] * 0.7)
		paper_scrap(img, s[0], s[1], s[2], s[3], s[4])
	for s in [[146, 98], [532, 104], [28, 226], [600, 238], [236, 46]]:
		float_shadow(img, s[0] + 4, s[1] + 16, 4.0)
		shaving(img, s[0], s[1])
	# 10) pilares e viga pintados; a viga termina em lápis
	pillar(img, PIL_L.x, PIL_L.y, BEAM_Y, 222, ["br0", "br1", "br2", "br3"], "pe3", "br1", 51)
	pillar(img, PIL_R.x, PIL_R.y, BEAM_Y, 222, ["br0", "br1", "br2", "br3"], "br1", "pe3", 52)
	for x0 in [PIL_L.x, PIL_R.x]:
		for y in range(60, 200, 3):
			if hsh(x0, y, 580) < 0.5:
				P(img, x0 + 7, y, "br1")
	beam(img, 146, 494, ["br0", "br1", "br2", "br3"], "br0", 53)
	for side in [[145, 78, -1], [495, 562, 1]]:
		pencil(img, side[0], BEAM_Y - 1, side[1], BEAM_Y - 1, 590 + side[2], 0.62, ["g1", "g2", "g3"], 0)
		pencil(img, side[0], BEAM_Y + 8, side[1], BEAM_Y + 8, 592 + side[2], 0.62, ["g1", "g2", "g3"], 0)
		pencil(img, side[1], BEAM_Y - 4, side[1], BEAM_Y + 11, 594 + side[2], 0.55, ["g2", "g2", "g3"], 0)
		hatch(img, Rect2i(mini(side[0], side[1]), BEAM_Y, absi(side[1] - side[0]), 8), 3, "g3", 0.5, 596, side[2])
	if not eq.is_empty():
		paint_old_r(img)
	# 11) aparelhos, sinal, gerador e gente (a arte final grava o fundo sem eles)
	if not eq.is_empty():
		place_gear(img, eq, people, gen)
	return img

func sierra(img: Image) -> void:
	## 3 cordilheiras a lápis azul; a mais perto apaga as linhas de trás e ganha hachura na encosta da sombra
	var layers = [[176.0, 30.0, 0.009, 451, 0.38, ["b3", "b3", "pe0"]], [186.0, 22.0, 0.015, 452, 0.5, ["b3", "b3", "pe0"]], [196.0, 14.0, 0.024, 453, 0.7, ["b2", "b3", "b3"]]]
	for li in layers.size():
		var ly = layers[li]
		var tops = []
		for x in range(-2, W + 3):
			var n = fbm1(x * ly[2], ly[3])
			var t = ly[0] - ly[1] * pow(maxf(n - 0.25, 0.0) / 0.75, 1.5) * 1.6
			tops.append(int(t))
		# apaga o que está atrás (preenche com o papel da camada)
		if li > 0:
			for x in W:
				for y in range(tops[x + 2] + 1, HZ):
					var v = 0.92 - 0.5 * pow(absf(x - 320.0) / 340.0, 2.0) - 0.3 * pow(absf(y - 150.0) / 230.0, 2.0)
					var c = pick(["pe1", "pe2", "pe3"], v - 0.08 * li, x, y)
					P(img, x, y, c)
		# hachura nas encostas viradas para a direita (sombra)
		for x in W:
			var slope = tops[x + 3] - tops[x + 1]
			if slope < 0:
				continue
			for y in range(tops[x + 2] + 2, mini(tops[x + 2] + 3 + li * 4 + slope * 3, HZ)):
				if posmod(x - y, 4 + (2 - li)) == 0 and bay(x, y) < 0.4 + li * 0.12:
					P(img, x, y, "b3" if li < 2 else "b2")
		var pts = []
		for x in range(0, W + 1, 3):
			pts.append(Vector2i(x, tops[mini(x + 2, tops.size() - 1)]))
		pencil_poly(img, pts, ly[3] * 10, ly[4], ly[5])

func cloud_sketch(img: Image, cx: int, cy: int, w: int, seed: int) -> void:
	## nuvem só em contorno: base reta e 4 corcovas, a lápis azul
	pencil(img, cx - w / 2, cy, cx + w / 2, cy, seed, 0.5, ["b3", "b3", "pe0"], 4)
	var bumps = [[-0.32, 0.2], [-0.08, 0.28], [0.16, 0.22], [0.34, 0.14]]
	for b in bumps:
		var bx = cx + int(b[0] * w)
		var r = b[1] * w
		var prev = Vector2i(int(bx - r), cy)
		for a in range(1, 13):
			var ang = PI - a * PI / 12.0
			var p = Vector2i(int(bx + cos(ang) * r), int(cy - sin(ang) * r * 0.8))
			if hsh(a, seed, 1) > 0.15:
				pencil(img, prev.x, prev.y, p.x, p.y, seed + a, 0.55, ["b2", "b3", "pe0"])
			prev = p

func splatter(img: Image) -> void:
	var n = 0
	var i = 0
	while n < 90 and i < 6000:
		i += 1
		var x = int(hsh(i, 0, 801) * W)
		var y = int(BEAM_Y + 12 + hsh(i, 1, 801) * (H - BEAM_Y - 12))
		if painted(x, y):
			continue
		# perto da beira da tinta
		var near = false
		for d in [Vector2i(6, 0), Vector2i(-6, 0), Vector2i(0, 6), Vector2i(0, -6), Vector2i(10, 4), Vector2i(-10, -4)]:
			if painted(x + d.x, y + d.y):
				near = true
		if not near:
			continue
		var r = 0.6 + hsh(i, 2, 801) * 1.8
		for yy in range(int(y - r) - 1, int(y + r) + 2):
			for xx in range(int(x - r * 1.3) - 1, int(x + r * 1.3) + 2):
				var dd = pow((xx - x) / (r * 1.3), 2.0) + pow((yy - y) / r, 2.0)
				if dd <= 1.0 and inside(xx, yy) and not painted(xx, yy):
					var c = "br2"
					if dd < 0.3 and r > 1.4:
						c = "br3"
					if yy > y + r * 0.4:
						c = "br1"
					P(img, xx, yy, c)
		n += 1

func sketch_props(img: Image) -> void:
	## desenhado e não pintado: janela e prateleira com potes na ala esquerda; banquinho e lampião na ala direita
	# janela
	pencil_poly(img, [Vector2i(84, 64), Vector2i(150, 64), Vector2i(150, 118), Vector2i(84, 118), Vector2i(84, 64)], 901, 0.62)
	pencil(img, 117, 64, 117, 118, 902, 0.5)
	pencil(img, 84, 91, 150, 91, 903, 0.5)
	hatch(img, Rect2i(86, 66, 30, 24), 3, "pe0", 0.6, 904, 1)
	# prateleira com potes
	pencil(img, 88, 150, 148, 150, 905, 0.68, ["g1", "g2", "g3"], 4)
	pencil(img, 94, 150, 96, 158, 906, 0.5)
	pencil(img, 142, 150, 140, 158, 907, 0.5)
	for j in [[96, 8, 10], [108, 6, 7], [118, 9, 12], [131, 6, 9]]:
		var x0 = j[0]
		var w = j[1]
		var h = j[2]
		pencil_poly(img, [Vector2i(x0, 149), Vector2i(x0, 149 - h), Vector2i(x0 + w, 149 - h), Vector2i(x0 + w, 149)], 910 + x0, 0.55)
		pencil(img, x0 + 1, 147 - h, x0 + w - 1, 147 - h, 911 + x0, 0.45)
	# banquinho (ala direita, fora do painel fixado não importa: é decoração)
	pencil_poly(img, [Vector2i(520, 204), Vector2i(548, 204)], 920, 0.66)
	pencil(img, 523, 204, 520, 226, 921, 0.6)
	pencil(img, 545, 204, 549, 226, 922, 0.6)
	pencil(img, 534, 205, 534, 222, 923, 0.4)
	pencil(img, 521, 216, 547, 216, 924, 0.4)
	# lampião pendurado na ponta da viga (traço)
	pencil(img, 552, BEAM_Y + 9, 552, 52, 930, 0.55)
	pencil_poly(img, [Vector2i(546, 52), Vector2i(558, 52), Vector2i(560, 68), Vector2i(544, 68), Vector2i(546, 52)], 931, 0.6)
	pencil(img, 548, 70, 556, 70, 932, 0.5)

func float_shadow(img: Image, cx: float, cy: float, rx: float) -> void:
	for y in range(int(cy) - 2, int(cy) + 3):
		for x in range(int(cx - rx) - 1, int(cx + rx) + 2):
			var d = pow((x - cx) / rx, 2.0) + pow((y - cy) / 1.6, 2.0)
			if d < 1.0 and bay(x, y) < 0.7 - d * 0.5 and inside(x, y) and not painted(x, y):
				sh(img, x, y, -1)

# ------------------------------------------------------------------ aparelhos do dojo (desenho próprio: madeira pintada que vira lápis nas pontas)
## a(x,y) = 0 pintado .. 1 só lápis. O contorno vira grafite com falhas; o miolo some (aparece o que está atrás) com hachura.
func pencilize(src: Image, a_fn: Callable, seed: int) -> Image:
	var out: Image = src.duplicate()
	var wdt = src.get_width()
	var hgt = src.get_height()
	for y in hgt:
		for x in wdt:
			var c = src.get_pixel(x, y)
			if c.a == 0.0:
				continue
			var a = a_fn.call(x, y)
			if a <= 0.0:
				continue
			var d = a + (bay(x, y) - 0.5) * 0.35
			var edge = is_ink(c)
			var inner = false
			if not edge:
				for nb in [Vector2i(1, 0), Vector2i(0, 1)]:
					var xx = x + nb.x
					var yy = y + nb.y
					if xx < wdt and yy < hgt:
						var c2 = src.get_pixel(xx, yy)
						if c2.a > 0.0 and not is_ink(c2) and absf(lum(c2) - lum(c)) > 0.12:
							inner = true
			if d > 0.55:
				var pr = vn1((x + y * 1.7) * 0.35, seed)
				if edge:
					if pr < 0.12:
						out.set_pixel(x, y, Color(0, 0, 0, 0))
					else:
						out.set_pixel(x, y, L.col("g1" if pr > 0.6 else "g2"))
				elif inner and pr > 0.25:
					out.set_pixel(x, y, L.col("g2" if pr > 0.6 else "g3"))
				elif posmod(x - y, 4) == 0 and d < 1.0 and pr > 0.3:
					out.set_pixel(x, y, L.col("g3"))
				else:
					out.set_pixel(x, y, Color(0, 0, 0, 0))
			elif d > 0.3 and not edge:
				if hsh(x, y, seed) < 0.5:
					out.set_pixel(x, y, Color(0, 0, 0, 0))
				elif hsh(x, y, seed + 1) < 0.3:
					out.set_pixel(x, y, L.col("br1"))
	return out

func vgrad(m: Image, x0: int, x1: int, y: int, ramp: Array, lift := 0.0) -> void:
	## faixa horizontal de cilindro: luz da esquerda (quente), sombra à direita
	for x in range(x0, x1 + 1):
		var t = float(x - x0) / maxf(x1 - x0, 1)
		var v = 0.9 - t * 0.75 + lift
		if t < 0.12:
			v -= 0.25
		P(m, x, y, pick(ramp, v, x, y))

func gear_bag() -> Image:
	var m: Image = L.blank(38, 80)
	var CAN = ["g2", "g3", "cream", "white"]
	# tampa de madeira (disco) e alças de corda até a gola
	L.ellipse(m, 19, 3, 13, 3, "br2")
	L.ellipse(m, 18, 2.5, 10, 1.6, "br3")
	for p in line_px(9, 5, 8, 12) + line_px(29, 5, 30, 12) + line_px(19, 6, 19, 12):
		P(m, p.x, p.y, "cream" if p.y % 2 == 0 else "br3")
	# gola de couro
	for y in range(12, 16):
		for x in range(5, 34):
			P(m, x, y, "br3" if y == 12 else ("br1" if y == 15 or x > 28 else "br2"))
	# corpo de lona
	for y in range(16, 76):
		var half = 14.0
		if y > 66:
			half = 14.0 * sqrt(maxf(1.0 - pow((y - 66.0) / 10.0, 2.0), 0.0))
		vgrad(m, int(19 - half), int(19 + half), y, CAN, 0.06 * sin(y * 0.4))
	# costura do topo e da base
	for x in range(6, 33):
		if x % 2 == 0:
			P(m, x, 17, "g2")
	# faixa azul da escola
	for y in range(24, 29):
		for x in range(5, 34):
			if m.get_pixel(x, y).a > 0.0:
				P(m, x, y, "b2" if y == 24 else ("b0" if x > 29 or y == 28 else "b1"))
	# cinta de aço (reforço)
	for y in range(62, 65):
		for x in range(5, 34):
			if m.get_pixel(x, y).a > 0.0:
				P(m, x, y, "st3" if y == 62 else ("st1" if y == 63 else "st0"))
		if y == 63:
			for x in [8, 14, 20, 26, 31]:
				P(m, x, 63, "white")
	# laçada de corda na costura do lado direito
	for y in range(30, 60):
		P(m, 29 + (y % 4) / 2, y, "br3" if y % 4 < 2 else "cream")
	# remendo de couro costurado
	for y in range(38, 49):
		for x in range(8, 18):
			var c = "br2"
			if y == 38 or x == 8:
				c = "br3"
			if y == 48 or x == 17:
				c = "br1"
			if (y == 38 or y == 48 or x == 8 or x == 17) and (x + y) % 2 == 0:
				c = "cream"
			P(m, x, y, c)
	# rachadura costurada (a escola reage à escala)
	var ck = [Vector2i(25, 31), Vector2i(22, 37), Vector2i(26, 43), Vector2i(23, 50)]
	for i in 3:
		for p in line_px(ck[i].x, ck[i].y, ck[i + 1].x, ck[i + 1].y):
			P(m, p.x, p.y, "ink")
			P(m, p.x + 1, p.y, "white")
	for s in [Vector2i(22, 34), Vector2i(26, 34), Vector2i(23, 40), Vector2i(27, 40), Vector2i(23, 47), Vector2i(27, 47)]:
		P(m, s.x, s.y, "b1")
	# fundo de couro
	for y in range(70, 77):
		for x in m.get_width():
			if m.get_pixel(x, y).a > 0.0:
				P(m, x, y, "br2" if y < 72 else "br1")
	# hachura a lápis no lado da sombra (o desenho por baixo da pintura)
	for y in range(18, 70):
		for x in range(27, 34):
			if posmod(x - y, 4) == 0 and m.get_pixel(x, y).a > 0.0 and hsh(x, y, 990) < 0.6:
				var c = m.get_pixel(x, y)
				m.set_pixel(x, y, L.shade(c, -1))
	return L.outlined(m)

func gear_speed() -> Image:
	var m: Image = L.blank(46, 36)
	for y in range(0, 7):
		for x in range(2, 44):
			P(m, x, y, "br3" if y == 0 else ("br1" if y == 6 else "br2"))
	for x in range(2, 44, 7):
		P(m, x, 3, "br1")
	for y in range(7, 10):
		P(m, 22, y, "st2")
		P(m, 23, y, "st3")
	L.ellipse(m, 23, 21, 6.5, 10, "br2")
	L.ellipse(m, 21, 18, 3.5, 6, "br3")
	for y in range(12, 32):
		for x in range(25, 30):
			if m.get_pixel(x, y).a > 0.0 and x > 25 + (y % 2):
				P(m, x, y, "br1")
	P(m, 20, 15, "cream")
	P(m, 20, 16, "cream")
	for y in range(11, 30, 3):
		P(m, 23, y, "br1")
	var o: Image = L.outlined(m)
	return pencilize(o, func(x, _y): return clampf((absf(x - 23.0) - 14.0) / 6.0, 0.0, 1.0), 991)

func gear_rope() -> Image:
	var m: Image = L.blank(18, 42)
	for y in 30:
		var x1 = 5 + int(2.0 * sin(y * 0.25))
		var x2 = 12 - int(2.0 * sin(y * 0.25))
		P(m, x1, y, "cream" if y % 3 else "br3")
		P(m, x2, y, "cream" if (y + 1) % 3 else "br3")
	for x in range(5, 13):
		P(m, x, 0, "br3")
	for hx in [3, 12]:
		for y in range(30, 41):
			for x in range(hx, hx + 3):
				P(m, x, y, "br3" if x == hx else ("br1" if x == hx + 2 else "br2"))
		P(m, hx + 1, 30, "st3")
	return L.outlined(m)

func gear_tread() -> Image:
	var m: Image = L.blank(88, 44)
	# base de madeira
	for y in range(34, 42):
		for x in range(6, 84):
			P(m, x, y, "br3" if y == 34 else ("br0" if y == 41 else ("br1" if y > 38 else "br2")))
	for x in range(10, 84, 12):
		for y in range(35, 41):
			P(m, x, y, "br1")
	# rolos nas pontas
	for rx in [10, 79]:
		L.ellipse(m, rx, 33, 4, 4, "br1")
		L.ellipse(m, rx - 1, 32, 2, 2, "br3")
	# lona da esteira com ripas
	for y in range(28, 33):
		for x in range(10, 80):
			var c = "cream" if y < 30 else "g3"
			if x % 5 == 0:
				c = "br3"
			P(m, x, y, c)
	# poste e corrimão
	for y in range(3, 34):
		for x in range(8, 12):
			P(m, x, y, "br3" if x == 8 else ("br1" if x == 11 else "br2"))
	for y in range(3, 7):
		for x in range(8, 34):
			P(m, x, y, "br3" if y == 3 else ("br1" if y == 6 else "br2"))
	for x in [30, 31, 32, 33]:
		P(m, x, 7, "br1")
	# lousinha com riscos de giz contando as voltas
	for y in range(9, 16):
		for x in range(13, 24):
			P(m, x, y, "d2" if (x == 13 or y == 9) else "d1")
	for x in [15, 17, 19, 21]:
		for y in range(11, 14):
			P(m, x, y, "white")
	for p in line_px(14, 14, 22, 11):
		P(m, p.x, p.y, "white")
	var o: Image = L.outlined(m)
	return pencilize(o, func(x, _y): return clampf((x - 58.0) / 18.0, 0.0, 1.0), 992)

func gear_dummy() -> Image:
	var m: Image = L.blank(68, 30)
	# esteira de palha
	for y in range(22, 29):
		var t = float(y - 22) / 6.0
		for x in range(int(4 - t * 2), int(64 + t * 2)):
			var c = "br3" if y % 2 == 0 else "y0"
			if x == int(4 - t * 2) or x == int(63 + t * 2) or y == 28:
				c = "br1"
			P(m, x, y, c)
	# boneco de palha amarrado: cabeça, tronco, braços, pernas
	L.ellipse(m, 12, 15, 6, 6, "br3")
	L.ellipse(m, 11, 13, 3, 3, "y0")
	L.ellipse(m, 30, 16, 12, 7, "br3")
	L.ellipse(m, 28, 13, 8, 3, "y0")
	for y in range(9, 12):
		for x in range(22, 36):
			P(m, x, y, "br2" if y == 11 else "br3")
	for y in range(21, 24):
		for x in range(22, 36):
			P(m, x, y, "br2")
	for y in [13, 18]:
		for x in range(40, 62):
			P(m, x, y, "br3")
			P(m, x, y + 1, "y0" if y == 13 else "br3")
			P(m, x, y + 2, "br2")
	# amarras de corda
	for bx in [17, 25, 35, 48, 58]:
		for y in range(8, 22):
			if m.get_pixel(bx, y).a > 0.0:
				P(m, bx, y, "cream" if y % 2 == 0 else "br1")
	var o: Image = L.outlined(m)
	return pencilize(o, func(x, _y): return clampf((14.0 - x) / 12.0, 0.0, 1.0), 993)

func gear_kick() -> Image:
	var m: Image = L.blank(82, 30)
	# calços de madeira
	for cx in [16, 64]:
		for y in range(20, 28):
			for x in range(cx - 5, cx + 6):
				P(m, x, y, "br2" if y < 24 else "br1")
	# tronco enrolado em lona
	for y in range(5, 22):
		var t = float(y - 5) / 16.0
		for x in range(6, 76):
			var v = 0.95 - absf(t - 0.3) * 1.3
			var c = pick(["g2", "g3", "cream", "white"], v, x, y)
			P(m, x, y, c)
	# casca nas pontas e o topo do tronco com anéis
	for y in range(5, 22):
		for x in range(6, 10):
			P(m, x, y, "br1" if x < 8 else "br2")
	L.ellipse(m, 5, 13, 3, 8, "br3")
	L.ellipse(m, 5, 13, 1.5, 4.5, "br2")
	P(m, 5, 13, "br1")
	# cintas de corda e a faixa azul
	for bx in [20, 38, 56]:
		for y in range(5, 22):
			for x in range(bx, bx + 3):
				P(m, x, y, "cream" if posmod(x + y, 3) else "br3")
	for y in range(5, 22):
		for x in range(28, 32):
			P(m, x, y, "b1" if x > 28 else "b2")
	# remendo
	for y in range(8, 15):
		for x in range(44, 52):
			P(m, x, y, "br2" if (x + y) % 2 or not (y == 8 or y == 14 or x == 44 or x == 51) else "cream")
	var o: Image = L.outlined(m)
	return pencilize(o, func(x, _y): return clampf((x - 60.0) / 16.0, 0.0, 1.0), 994)

func gear_compass() -> Image:
	## o gerador absurdo do dojo (proposta): um COMPASSO de desenhista gigante que anda sozinho e traça a roda de treino no chão
	var m: Image = L.blank(48, 116)
	var hinge = Vector2(22, 15)
	var needle = Vector2(8, 113)
	var pen = Vector2(40, 101)
	# perna da agulha
	thick(m, hinge, needle - Vector2(0, 7), 2.2, ["st1", "st2", "st3"])
	for y in range(int(needle.y) - 7, int(needle.y) + 1):
		P(m, int(needle.x), y, "st3" if y < needle.y - 2 else "st2")
	# perna do lápis + presilha + lápis de madeira apontado
	thick(m, hinge, pen, 2.2, ["st1", "st2", "st3"])
	for y in range(92, 100):
		for x in range(37, 44):
			P(m, x, y, "st1" if y > 93 and y < 98 else "st2")
	P(m, 42, 95, "st3")
	for y in range(100, 109):
		for x in range(39 + (y - 100) / 4, 43 - (y - 100) / 4):
			P(m, x, y, "br3" if y < 106 else "cream")
	P(m, 40, 109, "g1")
	P(m, 41, 110, "ink")
	P(m, 40, 110, "g1")
	# arco de ajuste com rosca
	for a in range(0, 17):
		var t = float(a) / 16.0
		var p = hinge.lerp(Vector2(14, 60), 1.0).lerp(Vector2(33, 58), t)
		P(m, int(p.x), int(p.y), "st2")
		P(m, int(p.x), int(p.y) + 1, "st1")
	L.ellipse(m, 24, 58, 2.5, 2.5, "st3")
	P(m, 24, 58, "st1")
	# dobradiça e cabo de madeira
	L.ellipse(m, 22, 15, 5, 5, "st2")
	L.ellipse(m, 21, 14, 2.5, 2.5, "st3")
	P(m, 22, 15, "st0")
	for y in range(0, 10):
		for x in range(19, 26):
			var c = "br2"
			if x == 19:
				c = "br3"
			elif x == 25:
				c = "br1"
			if y % 3 == 0 and x > 19 and x < 25:
				c = "br1"
			P(m, x, y, c)
	return L.outlined(m)

func thick(m: Image, a: Vector2, b: Vector2, r: float, ramp: Array) -> void:
	var d = b - a
	var n = d.length()
	var nrm = Vector2(-d.y, d.x) / n
	for i in int(n) + 1:
		var p = a + d * (i / n)
		for k in range(-int(r), int(r) + 1):
			var q = p + nrm * k
			var c = ramp[1]
			if k < 0:
				c = ramp[2]
			elif k > 0:
				c = ramp[0]
			P(m, int(round(q.x)), int(round(q.y)), c)

func icon_compass() -> Image:
	var m: Image = L.blank(14, 14)
	for p in line_px(7, 2, 2, 13):
		P(m, p.x, p.y, "st3")
	for p in line_px(7, 2, 12, 11):
		P(m, p.x, p.y, "st2")
	for p in line_px(4, 8, 10, 8):
		P(m, p.x, p.y, "st1")
	P(m, 12, 12, "br3")
	P(m, 12, 13, "g1")
	P(m, 7, 0, "br2")
	P(m, 7, 1, "br2")
	P(m, 6, 2, "st2")
	P(m, 8, 2, "st2")
	return L.outlined(m)

func dojo_gear() -> Dictionary:
	return {"bag": gear_bag(), "speed": gear_speed(), "rope": gear_rope(), "tread": gear_tread(), "dummy": gear_dummy(),
		"kick": gear_kick(), "compass": gear_compass(), "icon": icon_compass()}

func compass_circle(img: Image) -> void:
	## a roda de treino que o compasso traça, a lápis azul; ainda falta um pedaço (está desenhando)
	var cx = P_COMP.x
	var cy = P_COMP.y
	var prev = Vector2i(cx + 34, cy)
	for a in range(1, 49):
		var ang = a * TAU / 48.0
		var p = Vector2i(int(cx + cos(ang) * 34.0), int(cy + sin(ang) * 8.0))
		if a < 42:
			pencil(img, prev.x, prev.y, p.x, p.y, 1000 + a, 0.72 if a < 6 else 0.55, ["b1", "b2", "b3"], 0, true)
		prev = p
	for k in 5:
		sh(img, cx + 2 + k, cy + 2, -1)

func place_gear(img: Image, eq: Dictionary, people: bool, gen: bool) -> void:
	# pera na mão-francesa do pilar direito, corda no pino do esquerdo
	for x in range(P_SPEED.x - 4, PIL_R.x):
		P(img, x, P_SPEED.y - 3, "ink")
		P(img, x, P_SPEED.y - 2, "br2")
		P(img, x, P_SPEED.y - 1, "br1")
		P(img, x, P_SPEED.y, "ink")
	for i in 14:
		P(img, PIL_R.x - 1 - i, P_SPEED.y + i, "ink")
		P(img, PIL_R.x - 2 - i, P_SPEED.y + i, "br1")
		P(img, PIL_R.x - 3 - i, P_SPEED.y + i, "ink")
	blend(img, eq.speed, P_SPEED.x - 24, P_SPEED.y)
	for x in range(PIL_L.y, P_ROPE.x + 2):
		P(img, x, P_ROPE.y - 2, "ink")
		P(img, x, P_ROPE.y - 1, "br2")
		P(img, x, P_ROPE.y, "ink")
	blend(img, eq.rope, P_ROPE.x - 9, P_ROPE.y - 1)
	# saco: corda da viga até a tampa
	for y in range(BEAM_Y + 10, P_BAG.y + 2):
		P(img, P_BAG.x - 1, y, "ink")
		P(img, P_BAG.x + 2, y, "ink")
		P(img, P_BAG.x, y, "cream" if posmod(y, 3) else "br3")
		P(img, P_BAG.x + 1, y, "br3" if posmod(y, 3) else "cream")
	blend(img, eq.bag, P_BAG.x - 20, P_BAG.y)
	if gen:
		compass_circle(img)
	var items = []
	items.append([P_SIGN.y + 33, draw_sign.bind(img, 0)])
	items.append([P_TREAD2.y, floor_obj.bind(img, eq.tread, P_TREAD2, Vector2i(45, 43), 42.0)])
	items.append([P_DUMMY2.y, floor_obj.bind(img, eq.dummy, P_DUMMY2, Vector2i(34, 29), 32.0)])
	items.append([P_KICK.y, floor_obj.bind(img, eq.kick, P_KICK, Vector2i(41, 28), 38.0)])
	if gen:
		items.append([P_COMP.y, floor_obj.bind(img, eq.compass, P_COMP, Vector2i(9, 114), 6.0)])
	if people:
		items.append([P_COACH.y, person.bind(img, "coach_idle_gym", P_COACH, 0, false)])
		items.append([P_ST1.y, person.bind(img, "student_1", P_ST1, 1, true)])
		items.append([P_ST3.y, person.bind(img, "student_3", P_ST3, 2, true)])
		items.append([P_FIGHTER.y, person.bind(img, "fighter_idle_glove_l3_disc", P_FIGHTER, 0, false)])
	items.sort_custom(func(a, b): return a[0] < b[0])
	for it in items:
		it[1].call()

# ------------------------------------------------------------------ números do clique (contorno forte no papel claro)
func click_numbers(img: Image, crit: bool) -> void:
	L.text(img, "+2,4T", 352, 168, "white", 1, null, "ink")
	L.text(img, "+2,4T", 366, 150, "white", 1, null, "ink")
	L.text(img, "+2,4T", 340, 136, "g3", 1, null, "ink")
	if crit:
		L.text(img, "+48T!", 352, 118, "r3", 2, null, "ink")

func hud_strip_dojo(im: Image) -> void:
	L.R(im, 0, 0, 640, 18, "d1")
	L.R(im, 0, 17, 640, 1, "ink")
	L.text(im, "TREINO 2,4QA  +61T/S   $ 9,8T", 6, 5, "gr3", 1, null, "ink")
	L.text_right(im, "DOJO NO FIM DA REALIDADE: TREINO X32", 634, 5, "y1", 1)
	L.R(im, 0, 330, 640, 30, "d1")
	L.R(im, 0, 330, 640, 1, "ink")
	for i in 4:
		L.button(im, 92 + i * 92, 336, 86, 18, "r1" if i == 0 else "d2", ["SACO", "ESTEIRA", "CORDA", "PERA"][i])
	L.button(im, 510, 334, 100, 22, "r2", "PASSAR O POSTO")

# ------------------------------------------------------------------ rachadura do crítico (F6): rasgo no papel, 4 quadros, fecha em < 1 s
const TEAR := [Vector2i(268, 147), Vector2i(261, 136), Vector2i(264, 124), Vector2i(252, 113), Vector2i(255, 101), Vector2i(241, 92), Vector2i(236, 79), Vector2i(222, 72), Vector2i(214, 60)]
const TEAR_B := [Vector2i(252, 113), Vector2i(240, 116), Vector2i(229, 112)]
const TEAR_W := [1.0, 5.0, 2.5, 0.0]
const TEAR_MS := [80, 300, 300, 250]

func tear_frame(base: Image, q: int) -> Image:
	var img: Image = base.duplicate()
	var paths = [TEAR, TEAR_B]
	for pi in 2:
		var pts: Array = paths[pi]
		var lens = [0.0]
		for i in pts.size() - 1:
			lens.append(lens[-1] + Vector2(pts[i + 1] - pts[i]).length())
		var tot = lens[-1]
		var wmax = TEAR_W[q] * (1.0 if pi == 0 else 0.55)
		for y in range(40, 160):
			for x in range(200, 280):
				var best = 99.0
				var bt = 0.0
				var side = 0.0
				for i in pts.size() - 1:
					var a = Vector2(pts[i])
					var b = Vector2(pts[i + 1])
					var ab = b - a
					var t = clampf((Vector2(x, y) - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
					var pp = a + ab * t
					var d = (Vector2(x, y) - pp).length()
					if d < best:
						best = d
						bt = (lens[i] + t * ab.length()) / tot
						side = signf(ab.x * (y - a.y) - ab.y * (x - a.x))
				var w = wmax * pow(sin(PI * clampf(bt, 0.02, 0.98)), 0.6)
				if pi == 1:
					w = wmax * pow(1.0 - bt, 0.7)
				w += 0.6 * (hsh(x, y, 1100) - 0.5) * minf(wmax, 1.0)
				if q == 0:
					if best < 0.7:
						P(img, x, y, "ink")
					elif best < 1.6 and hsh(x, y, 1101) < 0.3:
						P(img, x, y, "white")
				elif q == 3:
					if best < 0.6 and hsh(x, y, 1102) < 0.6:
						sh(img, x, y, -1)
				else:
					if best < w * 0.5:
						# a página de baixo: papel com a grade azul
						P(img, x, y, "b3" if (posmod(x, 6) == 0 or posmod(y, 6) == 0) else "pe1")
						if best > w * 0.5 - 1.0:
							P(img, x, y, "pe0")
					elif best < w * 0.5 + 1.2:
						P(img, x, y, "white" if hsh(x, y, 1103) < 0.6 else "pe3")
					elif best < w * 0.5 + 2.4 and side > 0:
						sh(img, x, y, -1)
	return img

func tear_sheet(scene: Image) -> void:
	var r = Rect2i(196, 44, 120, 120)
	var z = 3
	var b: Image = L.blank(4 * (r.size.x * z + 12) + 12, r.size.y * z + 400 + 70)
	L.R(b, 0, 0, b.get_width(), b.get_height(), "ink")
	label(b, "RACHADURA DO CRÍTICO (F6): O SOCO RASGA A PÁGINA E APARECE A PÁGINA DE BAIXO (PAPEL COM A GRADE AZUL). 4 QUADROS, 930 MS, FECHA SOZINHA.", 12, 8, "y1")
	label(b, "SÓ NO CRÍTICO E SÓ NO DOJO. NASCE NA QUINA DA ZONA DO ALVO E CORRE PARA CIMA E PARA A ESQUERDA: NÃO COBRE O SACO, O LUTADOR NEM O NÚMERO.", 12, 20, "cream")
	var names = ["1 ABRE (80 MS)", "2 ABERTA (300 MS)", "3 FECHANDO (300 MS)", "4 CICATRIZ (250 MS), DEPOIS SOME"]
	for q in 4:
		var fr = tear_frame(scene, q)
		var x = 12 + q * (r.size.x * z + 12)
		blend(b, scaled(fr.get_region(r), z), x, 36)
		label(b, names[q], x, 40 + r.size.y * z, "cream")
	var full = tear_frame(scene, 1)
	click_numbers(full, true)
	hud_strip_dojo(full)
	var yb = 56 + r.size.y * z
	label(b, "QUADRO 2 NA TELA INTEIRA (1X), COM O NÚMERO DO CRÍTICO:", 12, yb, "y1")
	blend(b, full, 12, yb + 14)
	label(b, "A PÁGINA DE BAIXO É UMA CAMADA PRONTA; O RASGO É UMA MÁSCARA POR QUADRO (SEM MODULATE).", 664, yb + 14, "g3")
	label(b, "QUADROS = SOBREPOSIÇÃO 640X360 OU RECORTE 120X120 EM (196,44).", 664, yb + 26, "g3")
	b.save_png(MOCK + "fase10f_dojo_rasgo_critico.png")

# ------------------------------------------------------------------ pranchas
func gear_sheet(eq: Dictionary) -> void:
	var z = 3
	var b: Image = L.blank(1280, 420)
	L.R(b, 0, 0, 1280, 420, "pe2")
	L.R(b, 0, 0, 1280, 30, "ink")
	label(b, "APARELHOS DO DOJO (DESENHO PRÓPRIO, 3X): MADEIRA E LONA PINTADAS QUE VIRAM LÁPIS NAS PONTAS. REFORÇO, RACHADURA COSTURADA E REMENDO.", 10, 10, "y1")
	var items = [["bag", "SACO DE LONA (BOXE/BÁSICO)"], ["speed", "PERA NA TÁBUA"], ["rope", "CORDA"], ["tread", "ESTEIRA DE MADEIRA"], ["dummy", "BONECO DE PALHA (JIU-JITSU)"], ["kick", "TRONCO ENROLADO (MUAY THAI)"]]
	var x = 12
	var y = 44
	for it in items:
		var im: Image = eq[it[0]]
		var s = scaled(im, z)
		if x + s.get_width() > 1270:
			x = 12
			y = 250
		blend(b, s, x, y)
		L.text(b, it[1], x, y + s.get_height() + 6, "d1", 1)
		x += s.get_width() + 26
	b.save_png(MOCK + "fase10f_dojo_aparelhos.png")

func gen_sheet(eq: Dictionary, scene: Image) -> void:
	var b: Image = L.blank(1100, 470)
	L.R(b, 0, 0, 1100, 470, "ink")
	label(b, "GERADOR ABSURDO DO DOJO (PROPOSTA): O COMPASSO. UM COMPASSO DE DESENHISTA GIGANTE QUE ANDA SOZINHO E TRAÇA A RODA DE TREINO NO CHÃO.", 10, 8, "y1")
	label(b, "NOME E TEXTO SÃO DO ROTEIRISTA. FORA DA LISTA PROIBIDA: NÃO É SOMBRA, ECO, CÓPIA, ALIENÍGENA, FEIXE, VERDE, GENTE, ALMA NEM BRASA.", 10, 20, "cream")
	# sprite 3x
	var c3 = scaled(eq.compass, 3)
	L.R(b, 10, 36, c3.get_width() + 8, c3.get_height() + 8, "pe2")
	blend(b, c3, 14, 40)
	label(b, "SPRITE 48X118, 3X (PÉ = AGULHA)", 10, 48 + c3.get_height(), "cream")
	# na cena 3x
	var r = Rect2i(362, 118, 120, 134)
	var crop = scaled(scene.get_region(r), 3)
	blend(b, crop, 190, 36)
	label(b, "NA SALA (3X): A RODA A LÁPIS AZUL AINDA ESTÁ SENDO TRAÇADA", 190, 44 + crop.get_height(), "cream")
	# ícone e cartão
	var ix = 570
	label(b, "ÍCONE 16X16 (1X E 4X)", ix, 40, "y1")
	L.R(b, ix, 54, 18, 18, "d1")
	blend(b, eq.icon, ix + 1, 55)
	L.R(b, ix + 30, 54, 70, 70, "d1")
	blend(b, scaled(eq.icon, 4), ix + 35, 59)
	label(b, "CARTÃO NA ABA EQUIPE (2X), COM 0 UNIDADES:", ix, 140, "y1")
	var card: Image = L.blank(150, 44)
	L.panel(card, 0, 0, 150, 44, "d1", "d2", "ink")
	L.R(card, 4, 4, 36, 36, "pe2")
	L.R(card, 4, 4, 36, 1, "ink")
	blend(card, scaled(eq.icon, 2), 6, 6)
	L.text(card, "O COMPASSO", 44, 5, "white", 1)
	L.text(card, "TRAÇA A RODA", 44, 15, "g3", 1)
	L.text(card, "+1,2T/S", 44, 27, "gr3", 1)
	L.text_right(card, "0 UNID.", 145, 27, "g2", 1)
	L.R(card, 118, 4, 28, 9, "y0")
	L.text(card, "NOVO", 121, 5, "ink", 1)
	blend(b, scaled(card, 2), ix, 156)
	label(b, "POR QUE ELE: O DOJO É UMA PÁGINA SENDO DESENHADA; QUEM AJUDA A ESCOLA AQUI", ix, 260, "cream")
	label(b, "É A FERRAMENTA DE QUEM DESENHA. CADA COMPASSO TRAÇA MAIS UMA RODA DE TREINO.", ix, 272, "cream")
	label(b, "POSES PARA A FINAL: PARADO, TRAÇANDO (GIRA 1 VOLTA EM 8 QUADROS), ANDANDO", ix, 290, "g3")
	label(b, "(PULA NA AGULHA). RODA PRONTA FICA NO CHÃO, A LÁPIS (CAMADA DO CENÁRIO).", ix, 302, "g3")
	b.save_png(MOCK + "fase10f_dojo_gerador.png")

func menu_view(empty: Image) -> Image:
	## vista do menu: o dojo vazio (com o sinal), sem HUD; o menu fica na ala esquerda, que é só papel e lápis
	var m: Image = empty.duplicate()
	L.text(m, "FIGHTCLICKER", 26, 52, "d1", 3, null, null)
	L.text(m, "FIGHTCLICKER", 24, 50, "r2", 3, null, "ink")
	var labels = ["CONTINUAR", "NOVO JOGO", "OPÇÕES", "SAIR"]
	for i in 4:
		L.button(m, 24, 96 + i * 28, 118, 20, "r2" if i == 0 else "d2", labels[i])
	return m

func before_after(hud: Image) -> void:
	var before = Image.load_from_file(MOCK + "fase10f_dojo_a_pagina_x2.png")
	before.convert(Image.FORMAT_RGBA8)
	var BW = 1280 * 2 + 48
	var b: Image = L.blank(BW, 720 + 80)
	L.R(b, 0, 0, BW, b.get_height(), "ink")
	L.text(b, "FASE 10F - DOJO NO FIM DA REALIDADE: ANTES (CONCEITO A) E DEPOIS (AMOSTRA), 2X", 16, 10, "y1", 2, "d1")
	blend(b, before, 16, 40)
	blend(b, scaled(hud, 2), 1280 + 32, 40)
	label(b, "ANTES: CONCEITO A ESCOLHIDO PELO DONO (RECORTE LISO, TRAÇO UNIFORME, APARELHOS REPINTADOS).", 16, 766, "g3", 2)
	label(b, "DEPOIS: PINCELADA E RESPINGO NA BORDA, LÁPIS COM PRESSÃO, SERRAS EM CAMADAS, APARELHOS PRÓPRIOS, COMPASSO.", 1280 + 32, 766, "y2", 2)
	b.save_png(MOCK + "fase10f_dojo_antes_depois.png")

func paint_old_r(img: Image) -> void:
	var Rimg: Image = L.blank(24, 32)
	L.text(Rimg, "R", 0, 0, "b1", 4)
	for y in 32:
		for x in 24:
			if Rimg.get_pixel(x, y).a > 0.0 and hsh(x, y, 61) > 0.04:
				P(img, 228 + x, 126 + y, "b2" if (y < 4 or (x < 4 and y < 28)) else "b1")

# ================================================================== ARTE FINAL (aprovada a amostra em 2026-12-15: só acabamento)
const OUT_EQ := "assets/sprites/equipment/"
const OUT_DOJO := "assets/sprites/dojo/"
const COMP_FW := 96
const COMP_FH := 124
const COMP_PIV := Vector2i(48, 120)
const RING_RX := 34.0
const RING_RY := 8.0
const SIGN_PIV := Vector2i(23, 34)
const TEAR_RECT := Rect2i(196, 44, 120, 120)

var REG := {}
var NO_ASSETS := false

func _init() -> void:
	var args = OS.get_cmdline_user_args()
	R = args[0].replace("\\", "/").trim_suffix("/") + "/"
	NO_ASSETS = args.has("--no-assets")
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
	DirAccess.make_dir_recursive_absolute(R + OUT_DOJO)
	# 1) cenário (sem aparelhos e sem gente): o mesmo desenho da amostra aprovada + o R de raiz certo
	var bg: Image = dojo_bg()
	save_sheet("dojo_bg", OUT_DOJO + "dojo_bg.png", [bg], 0.0, Vector2i.ZERO, {"pos": [0, 0], "layer": "fundo"})
	# 2) o sinal do último desafio (2 quadros: normal e hover)
	var sg := sign_img()
	save_sheet("dojo_sign", OUT_DOJO + "dojo_sign.png", [sg, hover_of(sg)], 0.0, SIGN_PIV,
		{"spot": [P_SIGN.x - 1 + SIGN_PIV.x, P_SIGN.y - 1 + SIGN_PIV.y], "sort_y": P_SIGN.y - 1 + SIGN_PIV.y,
		"hover_rect": [P_SIGN.x - 1, P_SIGN.y - 1, sg.get_width(), sg.get_height()], "notes": "quadro 0 normal, 1 hover (contorno y1). Sombra no chão já está no dojo_bg."})
	# 3) aparelhos (37 folhas, mesmo contrato das _temple)
	var eqsheets = equipment_all()
	# 4) o Compasso (gerador): parado, traçando, a roda no chão, ícone e retrato do cartão
	compass_all()
	# 5) rasgo do crítico (4 quadros)
	tear_all(bg)
	# 6) vista do menu
	var menu: Image = bg.duplicate()
	blend(menu, sg, P_SIGN.x - 1, P_SIGN.y - 1)
	save_sheet("menu_parede_dojo", "assets/sprites/menu/menu_parede_dojo.png", [menu], 0.0, Vector2i.ZERO,
		{"pos": [0, 0], "notes": "fundo do menu principal depois de chegar ao dojo (permanent.dojo_reached), como o menu_parede_templo: sem cartazes."})
	# 7) registro + pranchas de conferência
	if not NO_ASSETS:
		var fj = FileAccess.open(R + "tools/art/fase10f_dojo_sprites.json", FileAccess.WRITE)
		fj.store_string(JSON.stringify(registry_doc(), "\t"))
		fj.close()
	var scene := compose_final(bg, sg, eqsheets)
	scene.save_png(MOCK + "fase10f_dojo_final.png")
	var hud: Image = scene.duplicate()
	click_numbers(hud, false)
	hud_strip_dojo(hud)
	scaled(hud, 2).save_png(MOCK + "fase10f_dojo_final_x2.png")
	equipment_board(eqsheets)
	print("10f dojo final: ", REG.size(), " peças | cena fora da paleta = ", off_palette(scene), " | fundo = ", off_palette(bg))
	quit()

# ------------------------------------------------------------------ gravação e registro
func save_sheet(id: String, rel: String, frames: Array, fps: float, piv: Vector2i, extra := {}) -> Image:
	var fw: int = frames[0].get_width()
	var fh: int = frames[0].get_height()
	var sheet: Image = L.blank(fw * frames.size(), fh)
	for i in frames.size():
		blend(sheet, frames[i], i * fw, 0)
	var bad = off_palette(sheet)
	if bad > 0:
		print("AVISO fora da paleta: ", id, " = ", bad)
	if not NO_ASSETS:
		sheet.save_png(R + rel)
	var e = {"rel": rel.replace("assets/sprites/", ""), "frame_size": [fw, fh], "frames": frames.size(), "fps": fps, "pivot": [piv.x, piv.y]}
	for k in extra:
		e[k] = extra[k]
	REG[id] = e
	return sheet

func registry_doc() -> Dictionary:
	return {"_doc": "Fase 10f (Diretor de Arte): arte final do DOJO NO FIM DA REALIDADE, conceito A Página em branco. Gerador: tools/art/make_arte_fase10f_dojo.gd. Mesmo formato do fase9c1_aparelhos.json (rel a partir de assets/sprites/). O UI/UX registra no manifest.",
		"draw_order": ["dojo_bg", "dojo_compass_ring (no chão, antes da ordem por y)", "aparelhos de parede: speed_bag_*_wall_dojo (436,46), rope_*_idle_dojo no pino (181,111), bag no gancho (336,183)",
			"ordenados por y: dojo_sign, aparelhos de chão, dojo_compass_*, gente", "números do clique", "dojo_tear (só no crítico, por cima do fundo e por baixo de aparelhos e gente)"],
		"points": {"fighter": [303, 272], "bag": [336, 183], "hooks": [258, 336], "speed_bag_wall": [436, 46], "rope_hook": [181, 111],
			"sign": [P_SIGN.x - 1 + SIGN_PIV.x, P_SIGN.y - 1 + SIGN_PIV.y], "compass_suggested": [P_COMP.x, P_COMP.y],
			"zona_do_alvo": [273, 150, 98, 142], "painel_fixado_cobre_x": 506},
		"sprites": REG}

# ------------------------------------------------------------------ cenário
func dojo_bg() -> Image:
	var img: Image = amostra({}, false, false)
	# R de raiz da escola (o símbolo aprovado da 6d3), pintado na madeira: tinta azul com o veio aparecendo
	var sym = Image.load_from_file(R + "assets/sprites/garage/wall_school_symbol.png")
	sym.convert(Image.FORMAT_RGBA8)
	var lums = []
	for y in sym.get_height():
		for x in sym.get_width():
			var c = sym.get_pixel(x, y)
			if c.a > 0.0 and not lums.has(snappedf(lum(c), 0.001)):
				lums.append(snappedf(lum(c), 0.001))
	lums.sort()
	var ox = 222
	var oy = 118
	for y in sym.get_height():
		for x in sym.get_width():
			var c = sym.get_pixel(x, y)
			if c.a == 0.0:
				continue
			var t = float(lums.find(snappedf(lum(c), 0.001))) / maxf(lums.size() - 1, 1)
			var n = "b0" if t < 0.34 else ("b1" if t < 0.75 else "b2")
			if hsh(x, y, 1201) < 0.06:
				continue   # tinta gasta: aparece a madeira
			if posmod(ox + x - 70, 13) == 0 and n != "b0":
				n = "b0"   # a junta da tábua marca a tinta
			P(img, ox + x, oy + y, n)
	# pino da corda no pilar esquerdo e mão-francesa da pera no pilar direito (fazem parte da parede)
	for x in range(P_SPEED.x - 4, PIL_R.x):
		P(img, x, P_SPEED.y - 3, "ink")
		P(img, x, P_SPEED.y - 2, "br2")
		P(img, x, P_SPEED.y - 1, "br1")
		P(img, x, P_SPEED.y, "ink")
	for i in 14:
		P(img, PIL_R.x - 1 - i, P_SPEED.y + i, "ink")
		P(img, PIL_R.x - 2 - i, P_SPEED.y + i, "br1")
		P(img, PIL_R.x - 3 - i, P_SPEED.y + i, "ink")
	for x in range(PIL_L.y, P_ROPE.x + 2):
		P(img, x, P_ROPE.y - 2, "ink")
		P(img, x, P_ROPE.y - 1, "br2")
		P(img, x, P_ROPE.y, "ink")
	# sombra do sinal no chão (o sinal é peça separada por causa do hover)
	shade_ellipse(img, P_SIGN.x + 22, P_SIGN.y + 31, 22.0, 4.0, -1)
	return img

func hover_of(src: Image) -> Image:
	var out: Image = src.duplicate()
	for y in src.get_height():
		for x in src.get_width():
			var c = src.get_pixel(x, y)
			if c.a > 0.0 and is_ink(c):
				var outer = false
				for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					var xx = x + d.x
					var yy = y + d.y
					if xx < 0 or yy < 0 or xx >= src.get_width() or yy >= src.get_height() or src.get_pixel(xx, yy).a == 0.0:
						outer = true
				if outer:
					out.set_pixel(x, y, L.col("y1"))
	return out

# ------------------------------------------------------------------ movimento das folhas originais (para os desenhos novos)
## para cada linha y, quanto o desenho andou para o lado entre o quadro de referência e o quadro q da folha original
func row_motion(ref: Image, fr: Image) -> Array:
	var h = ref.get_height()
	var dx = []
	var ok = []
	for y in h:
		var a = _row_c(ref, y)
		var b = _row_c(fr, y)
		if a >= 0.0 and b >= 0.0:
			dx.append(b - a)
			ok.append(true)
		else:
			dx.append(0.0)
			ok.append(false)
	# linhas sem medida: copia a vizinha mais perto
	for y in h:
		if ok[y]:
			continue
		for d in range(1, h):
			if y - d >= 0 and ok[y - d]:
				dx[y] = dx[y - d]
				break
			if y + d < h and ok[y + d]:
				dx[y] = dx[y + d]
				break
	var sm = []
	for y in h:
		var s = 0.0
		var n = 0
		for k in range(-2, 3):
			if y + k >= 0 and y + k < h:
				s += dx[y + k]
				n += 1
		sm.append(s / n)
	return sm

func _row_c(im: Image, y: int) -> float:
	var s = 0.0
	var n = 0
	for x in im.get_width():
		if im.get_pixel(x, y).a > 0.0:
			s += x
			n += 1
	return s / n if n > 0 else -1.0

func moved(design: Image, dx: Array) -> Image:
	var out: Image = L.blank(design.get_width(), design.get_height())
	for y in design.get_height():
		var d = int(round(dx[y]))
		for x in design.get_width():
			var sx = x - d
			if sx >= 0 and sx < design.get_width():
				var c = design.get_pixel(sx, y)
				if c.a > 0.0:
					out.set_pixel(x, y, c)
	return out

func src_frames(id: String) -> Array:
	var e = spr(id)
	var n = int(e.frames) if e.has("frames") else 1
	var out = []
	for q in n:
		out.append(frame_of(id, q))
	return out

func fit(m: Image, fw: int, fh: int, ox := 0, oy := 0) -> Image:
	## põe o desenho (com contorno) num quadro fw x fh
	var out: Image = L.blank(fw, fh)
	blend(out, m, ox, oy)
	return out

# ------------------------------------------------------------------ desenhos dos aparelhos (l0 = gasto e remendado; l1 = reforçado)
func d_bag(lv: int) -> Image:
	var m: Image = L.blank(38, 74)
	var CAN = ["g2", "g3", "cream", "white"]
	L.ellipse(m, 19, 3, 13, 3, "br2")
	L.ellipse(m, 18, 2.5, 10, 1.6, "br3")
	for p in line_px(9, 5, 8, 11) + line_px(29, 5, 30, 11) + line_px(19, 6, 19, 11):
		P(m, p.x, p.y, "cream" if p.y % 2 == 0 else "br3")
	for y in range(11, 15):
		for x in range(5, 34):
			P(m, x, y, "br3" if y == 11 else ("br1" if y == 14 or x > 28 else "br2"))
	for y in range(15, 70):
		var half = 14.0
		if y > 61:
			half = 14.0 * sqrt(maxf(1.0 - pow((y - 61.0) / 9.5, 2.0), 0.0))
		vgrad(m, int(19 - half), int(19 + half), y, CAN, 0.06 * sin(y * 0.4))
	for x in range(6, 33):
		if x % 2 == 0:
			P(m, x, 16, "g2")
	if lv == 1:
		for y in range(22, 27):
			for x in range(5, 34):
				if m.get_pixel(x, y).a > 0.0:
					P(m, x, y, "b2" if y == 22 else ("b0" if x > 29 or y == 26 else "b1"))
		for y in range(56, 59):
			for x in range(5, 34):
				if m.get_pixel(x, y).a > 0.0:
					P(m, x, y, "st3" if y == 56 else ("st1" if y == 57 else "st0"))
		for x in [8, 14, 20, 26, 31]:
			P(m, x, 57, "white")
	else:
		# corda amarrada no lugar das cintas, e um segundo remendo
		for yb in [23, 56]:
			for y in range(yb, yb + 3):
				for x in range(5, 34):
					if m.get_pixel(x, y).a > 0.0:
						P(m, x, y, "cream" if posmod(x + y, 3) else "br3")
		for y in range(26, 33):
			for x in range(22, 29):
				P(m, x, y, "br3" if (x + y) % 2 or not (y == 26 or y == 32 or x == 22 or x == 28) else "cream")
	for y in range(28, 54):
		P(m, 29 + (y % 4) / 2, y, "br3" if y % 4 < 2 else "cream")
	for y in range(35, 45):
		for x in range(8, 18):
			var c = "br2"
			if y == 35 or x == 8:
				c = "br3"
			if y == 44 or x == 17:
				c = "br1"
			if (y == 35 or y == 44 or x == 8 or x == 17) and (x + y) % 2 == 0:
				c = "cream"
			P(m, x, y, c)
	var ck = [Vector2i(25, 29), Vector2i(22, 34), Vector2i(26, 40), Vector2i(23, 46)]
	if lv == 0:
		ck = [Vector2i(24, 40), Vector2i(21, 45), Vector2i(25, 50)]
	for i in ck.size() - 1:
		for p in line_px(ck[i].x, ck[i].y, ck[i + 1].x, ck[i + 1].y):
			P(m, p.x, p.y, "ink")
			P(m, p.x + 1, p.y, "white")
	for i in ck.size() - 1:
		var mm = (ck[i] + ck[i + 1]) / 2
		P(m, mm.x - 2, mm.y, "b1" if lv == 1 else "br1")
		P(m, mm.x + 2, mm.y, "b1" if lv == 1 else "br1")
	for y in range(65, 72):
		for x in m.get_width():
			if m.get_pixel(x, y).a > 0.0:
				P(m, x, y, "br2" if y < 67 else "br1")
	for y in range(17, 64):
		for x in range(27, 34):
			if posmod(x - y, 4) == 0 and m.get_pixel(x, y).a > 0.0 and hsh(x, y, 990) < 0.6:
				m.set_pixel(x, y, L.shade(m.get_pixel(x, y), -1))
	return fit(L.outlined(m), 40, 76)

func d_kick_hang(lv: int) -> Image:
	var m: Image = L.blank(32, 78)
	for y in range(0, 6):
		P(m, 15, y, "cream" if y % 2 else "br3")
		P(m, 16, y, "br3" if y % 2 else "cream")
	for y in range(5, 9):
		for x in range(7, 25):
			P(m, x, y, "br3" if y == 5 else ("br1" if y == 8 else "br2"))
	for y in range(9, 74):
		var half = 11.0
		if y > 68:
			half = 11.0 * sqrt(maxf(1.0 - pow((y - 68.0) / 6.0, 2.0), 0.0))
		vgrad(m, int(16 - half), int(16 + half), y, ["g2", "g3", "cream", "white"], 0.05 * sin(y * 0.3))
	for y in range(70, 76):
		for x in m.get_width():
			if m.get_pixel(x, y).a > 0.0:
				P(m, x, y, "br1" if (x + y) % 3 else "br2")
	for yb in [14, 38, 60]:
		for y in range(yb, yb + 3):
			for x in range(4, 29):
				if m.get_pixel(x, y).a > 0.0:
					P(m, x, y, "cream" if posmod(x + y, 3) else "br3")
	if lv == 1:
		for y in range(24, 28):
			for x in range(4, 29):
				if m.get_pixel(x, y).a > 0.0:
					P(m, x, y, "b2" if y == 24 else ("b0" if x > 24 else "b1"))
		for y in range(50, 53):
			for x in range(4, 29):
				if m.get_pixel(x, y).a > 0.0:
					P(m, x, y, "st3" if y == 50 else ("st1" if y == 51 else "st0"))
		for p in line_px(20, 29, 18, 34) + line_px(18, 34, 21, 37):
			P(m, p.x, p.y, "ink")
			P(m, p.x + 1, p.y, "white")
	for y in range(42, 50):
		for x in range(7, 14):
			P(m, x, y, "br2" if (x + y) % 2 or not (y == 42 or y == 49 or x == 7 or x == 13) else "cream")
	if lv == 0:
		for y in range(28, 34):
			for x in range(17, 23):
				P(m, x, y, "br3" if (x + y) % 2 or not (y == 28 or y == 33 or x == 17 or x == 22) else "cream")
	return fit(L.outlined(m), 34, 80)

func d_kick_rest(lv: int) -> Image:
	var m: Image = L.blank(82, 30)
	for cx in [16, 64]:
		for y in range(20, 28):
			for x in range(cx - 5, cx + 6):
				P(m, x, y, "br2" if y < 24 else "br1")
	for y in range(5, 22):
		var t = float(y - 5) / 16.0
		for x in range(6, 76):
			P(m, x, y, pick(["g2", "g3", "cream", "white"], 0.95 - absf(t - 0.3) * 1.3, x, y))
	for y in range(5, 22):
		for x in range(6, 10):
			P(m, x, y, "br1" if x < 8 else "br2")
	L.ellipse(m, 5, 13, 3, 8, "br3")
	L.ellipse(m, 5, 13, 1.5, 4.5, "br2")
	P(m, 5, 13, "br1")
	for bx in [20, 38, 56]:
		for y in range(5, 22):
			for x in range(bx, bx + 3):
				P(m, x, y, "cream" if posmod(x + y, 3) else "br3")
	if lv == 1:
		for y in range(5, 22):
			for x in range(28, 32):
				P(m, x, y, "b1" if x > 28 else "b2")
	for y in range(8, 15):
		for x in range(44, 52):
			P(m, x, y, "br2" if (x + y) % 2 or not (y == 8 or y == 14 or x == 44 or x == 51) else "cream")
	var c = m.get_region(Rect2i(2, 3, 78, 26))
	var o: Image = L.outlined(c)
	o = pencilize(o, func(x, _y): return clampf((x - 58.0) / 16.0, 0.0, 1.0), 994)
	return fit(o, 80, 28)

func d_dummy_rest(lv: int) -> Image:
	var m: Image = L.blank(68, 30)
	_dummy_lying(m, lv)
	var c = m.get_region(Rect2i(2, 2, 64, 28))
	var o: Image = L.outlined(c)
	o = pencilize(o, func(x, _y): return clampf((12.0 - x) / 12.0, 0.0, 1.0), 993)
	return fit(o, 66, 30)

func _dummy_lying(m: Image, lv: int) -> void:
	for y in range(22, 29):
		var t = float(y - 22) / 6.0
		for x in range(int(4 - t * 2), int(64 + t * 2)):
			var c = "br3" if y % 2 == 0 else "y0"
			if x == int(4 - t * 2) or x == int(63 + t * 2) or y == 28:
				c = "br1"
			P(m, x, y, c)
	L.ellipse(m, 12, 15, 6, 6, "br3")
	L.ellipse(m, 11, 13, 3, 3, "y0")
	L.ellipse(m, 30, 16, 12, 7, "br3")
	L.ellipse(m, 28, 13, 8, 3, "y0")
	for y in range(9, 12):
		for x in range(22, 36):
			P(m, x, y, "br2" if y == 11 else "br3")
	for y in range(21, 24):
		for x in range(22, 36):
			P(m, x, y, "br2")
	for y in [13, 18]:
		for x in range(40, 62):
			P(m, x, y, "br3")
			P(m, x, y + 1, "y0" if y == 13 else "br3")
			P(m, x, y + 2, "br2")
	for bx in [17, 25, 35, 48, 58]:
		for y in range(8, 22):
			if m.get_pixel(bx, y).a > 0.0:
				P(m, bx, y, "cream" if y % 2 == 0 else "br1")
	if lv == 1:
		for y in range(10, 22):
			for x in range(29, 32):
				if m.get_pixel(x, y).a > 0.0:
					P(m, x, y, "b1" if x > 29 else "b2")

func d_dummy_sit(lv: int) -> Image:
	var m: Image = L.blank(64, 58)
	# esteira de palha
	for y in range(50, 57):
		var t = float(y - 50) / 6.0
		for x in range(int(4 - t * 2), int(62 + t * 2)):
			var c = "br3" if y % 2 == 0 else "y0"
			if x == int(4 - t * 2) or x == int(61 + t * 2) or y == 56:
				c = "br1"
			P(m, x, y, c)
	# pernas esticadas
	for yb in [42, 47]:
		for x in range(30, 60):
			P(m, x, yb, "br3")
			P(m, x, yb + 1, "y0" if yb == 42 else "br3")
			P(m, x, yb + 2, "br3")
			P(m, x, yb + 3, "br2")
	for yb in [42, 47]:
		for y in range(yb, yb + 4):
			P(m, 60, y, "br2")
			P(m, 61, y, "br1")
	# tronco, braços, cabeça
	L.ellipse(m, 26, 34, 10, 13, "br3")
	L.ellipse(m, 23, 30, 5, 8, "y0")
	L.ellipse(m, 15, 37, 3, 9, "br2")
	L.ellipse(m, 37, 37, 3, 9, "br3")
	L.ellipse(m, 26, 13, 7, 7, "br3")
	L.ellipse(m, 24, 11, 3, 3, "y0")
	for x in range(22, 31):
		P(m, x, 21, "cream")
		P(m, x, 22, "br1")
	for yb in [29, 40]:
		for x in range(16, 37):
			if m.get_pixel(x, yb).a > 0.0:
				P(m, x, yb, "cream")
				P(m, x, yb + 1, "br1")
	for bx in [44, 53]:
		for y in range(42, 51):
			P(m, bx, y, "cream" if y % 2 == 0 else "br1")
	if lv == 1:
		for y in range(33, 37):
			for x in range(16, 37):
				if m.get_pixel(x, y).a > 0.0:
					P(m, x, y, "b2" if y == 33 else "b1")
	else:
		for y in range(23, 29):
			for x in range(27, 33):
				P(m, x, y, "br2" if (x + y) % 2 or not (y == 23 or y == 28 or x == 27 or x == 32) else "cream")
	var o: Image = L.outlined(m)
	o = pencilize(o, func(x, y): return clampf((10.0 - x) / 10.0, 0.0, 1.0) if y > 48 else 0.0, 995)
	return fit(o, 66, 60)

func d_speed_ball(m: Image, cx: int, cy: int, lv: int) -> void:
	for y in range(cy - 13, cy - 10):
		P(m, cx, y, "st2")
		P(m, cx + 1, y, "st3")
	L.ellipse(m, cx + 0.5, cy, 6.5, 10, "br2" if lv == 1 else "br3")
	L.ellipse(m, cx - 1.5, cy - 3, 3.5, 6, "br3" if lv == 1 else "y0")
	for y in range(cy - 9, cy + 11):
		for x in range(cx + 2, cx + 7):
			if m.get_pixel(x, y).a > 0.0 and x > cx + 2 + (y % 2):
				P(m, x, y, "br1")
	P(m, cx - 3, cy - 6, "cream")
	P(m, cx - 3, cy - 5, "cream")
	for y in range(cy - 10, cy + 9, 3):
		P(m, cx, y, "br1")

func d_board(m: Image, x0: int, x1: int, y0: int) -> void:
	for y in range(y0, y0 + 7):
		for x in range(x0, x1):
			P(m, x, y, "br3" if y == y0 else ("br1" if y == y0 + 6 else "br2"))
	for x in range(x0, x1, 7):
		P(m, x, y0 + 3, "br1")

func d_speed_wall(lv: int) -> Image:
	var m: Image = L.blank(46, 50)
	d_board(m, 2, 44, 0)
	d_speed_ball(m, 22, 21, lv)
	var o: Image = L.outlined(m)
	o = pencilize(o, func(x, _y): return clampf((absf(x - 23.0) - 14.0) / 6.0, 0.0, 1.0), 991)
	return fit(o, 48, 52)

func d_speed_floor(lv: int) -> Image:
	var m: Image = L.blank(42, 82)
	d_board(m, 4, 38, 2)
	d_speed_ball(m, 20, 23, lv)
	# poste de madeira pintada e pé
	for y in range(9, 75):
		if y > 10 and y < 34:
			continue
		for x in range(19, 23):
			P(m, x, y, "br3" if x == 19 else ("br1" if x == 22 else "br2"))
	for y in range(9, 12):
		for x in range(19, 23):
			P(m, x, y, "br2")
	if lv == 1:
		for y in range(48, 51):
			for x in range(18, 24):
				P(m, x, y, "st3" if y == 48 else "st1")
	else:
		for y in range(44, 52):
			for x in range(19, 23):
				P(m, x, y, "cream" if posmod(x + y, 3) else "br3")
	for y in range(74, 81):
		for x in range(10, 32):
			P(m, x, y, "br3" if y == 74 else ("br0" if y == 80 else ("br1" if y > 77 else "br2")))
	var o: Image = L.outlined(m)
	o = pencilize(o, func(x, y): return clampf((absf(x - 21.0) - 14.0) / 5.0, 0.0, 1.0) if y < 12 else 0.0, 996)
	return fit(o, 44, 84)

func d_rope_idle(lv: int) -> Image:
	var m: Image = L.blank(16, 38)
	for y in 28:
		var x1 = 4 + int(2.0 * sin(y * 0.25))
		var x2 = 11 - int(2.0 * sin(y * 0.25))
		P(m, x1, y, "cream" if y % 3 else "br3")
		P(m, x2, y, "cream" if (y + 1) % 3 else "br3")
	for x in range(4, 12):
		P(m, x, 0, "br3")
	for hx in [2, 11]:
		for y in range(28, 38):
			for x in range(hx, hx + 3):
				P(m, x, y, "br3" if x == hx else ("br1" if x == hx + 2 else "br2"))
		if lv == 1:
			P(m, hx + 1, 28, "st3")
			P(m, hx + 1, 37, "st2")
	return fit(L.outlined(m), 18, 40)

func d_rope_swing(src: Image) -> Image:
	## o arco da corda: mesma forma da original, na corda do dojo (crua com torção)
	var out: Image = src.duplicate()
	for y in src.get_height():
		for x in src.get_width():
			var c = src.get_pixel(x, y)
			if c.a == 0.0:
				continue
			if is_ink(c):
				continue
			out.set_pixel(x, y, L.col("cream" if posmod(x + y, 3) else "br3"))
	return out

func d_tread(lv: int, phase: int) -> Image:
	var m: Image = L.blank(88, 44)
	for y in range(34, 42):
		for x in range(6, 84):
			P(m, x, y, "br3" if y == 34 else ("br0" if y == 41 else ("br1" if y > 38 else "br2")))
	for x in range(10, 84, 12):
		for y in range(35, 41):
			P(m, x, y, "br1")
	for rx in [10, 79]:
		L.ellipse(m, rx, 33, 4, 4, "br1")
		var a = -phase * PI / 2.0
		P(m, int(rx + cos(a) * 2.0), int(33 + sin(a) * 2.0), "br3")
	for y in range(28, 33):
		for x in range(10, 80):
			var c = "cream" if y < 30 else "g3"
			if posmod(x + phase * 2, 5) == 0:
				c = "br3"
			P(m, x, y, c)
	for y in range(3, 34):
		for x in range(8, 12):
			P(m, x, y, "br3" if x == 8 else ("br1" if x == 11 else "br2"))
	for y in range(3, 7):
		for x in range(8, 34):
			P(m, x, y, "br3" if y == 3 else ("br1" if y == 6 else "br2"))
	if lv == 1:
		for y in range(9, 16):
			for x in range(13, 24):
				P(m, x, y, "d2" if (x == 13 or y == 9) else "d1")
		for x in [15, 17, 19, 21]:
			for y in range(11, 14):
				P(m, x, y, "white")
		for p in line_px(14, 14, 22, 11):
			P(m, p.x, p.y, "white")
	else:
		for x in range(20, 34):
			P(m, x, 4, "cream" if x % 2 else "br3")
			P(m, x, 5, "br3" if x % 2 else "cream")
	var c = m.get_region(Rect2i(2, 1, 84, 40))
	var o: Image = L.outlined(c)
	o = pencilize(o, func(x, _y): return clampf((x - 56.0) / 18.0, 0.0, 1.0), 992)
	return fit(o, 86, 42)

func equipment_all() -> Dictionary:
	var f = FileAccess.open(R + "tools/art/fase9c1_aparelhos.json", FileAccess.READ)
	var T: Dictionary = JSON.parse_string(f.get_as_text())
	f.close()
	var sheets = {}
	var keys = T.keys()
	keys.sort()
	for k in keys:
		var e: Dictionary = T[k]
		var id = str(k).replace("_temple", "_dojo")
		var lv = 1 if id.contains("_l1_") else 0
		var src_id = str(e.from)
		var n = int(e.frames)
		var fw = int(e.frame_size[0])
		var fh = int(e.frame_size[1])
		var frames = []
		var base: Image = null
		var ref_id = ""
		if id.begins_with("bag_"):
			base = d_bag(lv)
			ref_id = "bag_l%d_idle_gym" % lv
		elif id.begins_with("kick_bag_") and id.contains("_rest_"):
			base = d_kick_rest(lv)
		elif id.begins_with("kick_bag_"):
			base = d_kick_hang(lv)
			ref_id = "kick_bag_l%d_idle" % lv
		elif id.begins_with("grappling_dummy_") and id.contains("_rest_"):
			base = d_dummy_rest(lv)
		elif id.begins_with("grappling_dummy_"):
			base = d_dummy_sit(lv)
			ref_id = "grappling_dummy_l%d_idle" % lv
		elif id.begins_with("speed_bag_") and id.contains("_wall"):
			base = d_speed_wall(lv)
			ref_id = "speed_bag_l%d_wall_gym" % lv
		elif id.begins_with("speed_bag_"):
			base = d_speed_floor(lv)
			ref_id = "speed_bag_l%d_idle" % lv
		elif id.begins_with("rope_") and id.contains("_idle_"):
			base = d_rope_idle(lv)
		elif id.begins_with("rope_"):
			for q in n:
				frames.append(d_rope_swing(frame_of(src_id, q)))
		elif id.begins_with("treadmill_"):
			for q in n:
				frames.append(d_tread(lv, q if id.contains("_run_") else 0))
		if frames.is_empty():
			if n == 1 or ref_id == "":
				for q in n:
					frames.append(base)
			else:
				var ref: Image = frame_of(ref_id, 0)
				for q in n:
					var dx = row_motion(ref, frame_of(src_id, q))
					for y in dx.size():
						# o que é fixo não anda: poste e pé da pera, esteira do boneco, tábua da pera de parede
						if id.begins_with("speed_bag_") and not id.contains("_wall") and y >= 36:
							dx[y] = 0.0
						elif id.begins_with("speed_bag_") and id.contains("_wall") and y < 9:
							dx[y] = 0.0
						elif id.begins_with("grappling_dummy_") and y >= 49:
							dx[y] = 0.0
					frames.append(moved(base, dx))
		for q in frames.size():
			if frames[q].get_width() != fw or frames[q].get_height() != fh:
				frames[q] = fit(frames[q], fw, fh)
		sheets[id] = save_sheet(id, OUT_EQ + id + ".png", frames, float(e.fps), Vector2i(int(e.pivot[0]), int(e.pivot[1])), {"from": src_id, "motion_from": src_id if ref_id != "" else ""})
	return sheets

# ------------------------------------------------------------------ o Compasso
func compass_frame(a: float, bob: int) -> Image:
	var m: Image = L.blank(COMP_FW - 2, COMP_FH - 2)
	var foot = Vector2(COMP_PIV.x - 1, COMP_PIV.y - 1)
	var tip = foot + Vector2(cos(a) * RING_RX, sin(a) * RING_RY)
	var hinge = Vector2(foot.x + cos(a) * RING_RX * 0.5, 15 + bob)
	var behind = sin(a) < 0.0
	var legs = [[hinge, tip, true], [hinge, foot, false]] if behind else [[hinge, foot, false], [hinge, tip, true]]
	for lg in legs:
		var hh: Vector2 = lg[0]
		var tt: Vector2 = lg[1]
		if lg[2]:
			var clamp_at = hh.lerp(tt, 0.84)
			thick(m, hh, clamp_at, 2.2, ["st1", "st2", "st3"])
			for y in range(int(clamp_at.y) - 3, int(clamp_at.y) + 4):
				for x in range(int(clamp_at.x) - 3, int(clamp_at.x) + 4):
					P(m, x, y, "st1" if y > clamp_at.y - 2 and y < clamp_at.y + 2 else "st2")
			var pe = clamp_at.lerp(tt, 1.0)
			thick(m, clamp_at + Vector2(0, 3), pe - Vector2(0, 3), 1.6, ["br2", "br3", "br3"])
			for k in 3:
				var p = pe - Vector2(0, 3 - k)
				P(m, int(p.x), int(p.y), "cream" if k < 2 else "g1")
		else:
			thick(m, hh, tt - Vector2(0, 7), 2.2, ["st1", "st2", "st3"])
			for y in range(int(tt.y) - 7, int(tt.y) + 1):
				P(m, int(tt.x), y, "st3" if y < tt.y - 2 else "st2")
	# arco de ajuste
	var pa = hinge.lerp(foot, 0.45)
	var pb = hinge.lerp(tip, 0.45)
	for i in 17:
		var p = pa.lerp(pb, i / 16.0)
		P(m, int(p.x), int(p.y), "st2")
		P(m, int(p.x), int(p.y) + 1, "st1")
	var mid = pa.lerp(pb, 0.5)
	L.ellipse(m, mid.x, mid.y, 2.5, 2.5, "st3")
	P(m, int(mid.x), int(mid.y), "st1")
	# dobradiça e cabo de madeira
	L.ellipse(m, hinge.x, hinge.y, 5, 5, "st2")
	L.ellipse(m, hinge.x - 1, hinge.y - 1, 2.5, 2.5, "st3")
	P(m, int(hinge.x), int(hinge.y), "st0")
	for y in range(int(hinge.y) - 15, int(hinge.y) - 5):
		for x in range(int(hinge.x) - 3, int(hinge.x) + 4):
			var c = "br2"
			if x == int(hinge.x) - 3:
				c = "br3"
			elif x == int(hinge.x) + 3:
				c = "br1"
			if posmod(y, 3) == 0 and x > int(hinge.x) - 3 and x < int(hinge.x) + 3:
				c = "br1"
			P(m, x, y, c)
	return fit(L.outlined(m), COMP_FW, COMP_FH)

func compass_ring() -> Image:
	var w = int(RING_RX * 2) + 6
	var h = int(RING_RY * 2) + 6
	var img: Image = L.blank(w, h)
	var cx = w / 2
	var cy = h / 2
	var prev = Vector2i(cx + int(RING_RX), cy)
	var saved = PAINT
	PAINT = PackedByteArray()
	for a in range(1, 49):
		var ang = a * TAU / 48.0
		var p = Vector2i(int(cx + cos(ang) * RING_RX), int(cy + sin(ang) * RING_RY))
		pencil(img, prev.x, prev.y, p.x, p.y, 1000 + a, 0.6, ["b1", "b2", "b3"], 0, true)
		prev = p
	PAINT = saved
	return img

func compass_all() -> void:
	var idle = [compass_frame(0.0, 0), compass_frame(0.0, 1)]
	save_sheet("dojo_compass_idle", OUT_DOJO + "dojo_compass_idle.png", idle, 2.0, COMP_PIV,
		{"notes": "gerador do dojo, parado (a ponta do lápis na roda, o cabo sobe 1 px). Pé = a agulha."})
	var draw = []
	for q in 8:
		draw.append(compass_frame(q * TAU / 8.0, 0))
	save_sheet("dojo_compass_draw", OUT_DOJO + "dojo_compass_draw.png", draw, 8.0, COMP_PIV,
		{"notes": "traçando: o lápis dá 1 volta na roda em 8 quadros (1 s). Quando a ponta passa atrás (quadros 5..7) a perna do lápis fica atrás da agulha."})
	var ring = compass_ring()
	save_sheet("dojo_compass_ring", OUT_DOJO + "dojo_compass_ring.png", [ring], 0.0, Vector2i(ring.get_width() / 2, ring.get_height() / 2),
		{"notes": "a roda de treino a lápis azul, no chão, centrada no pé do compasso; desenhar antes da ordem por y."})
	var icon: Image = icon_compass()
	save_sheet("icon_dojo_compass", "assets/sprites/ui/icon_dojo_compass.png", [fit(icon, 16, 16, 0, 0)], 0.0, Vector2i.ZERO, {"notes": "ícone 16x16 do gerador (cartão da aba EQUIPE, loja)."})
	var card: Image = L.blank(32, 32)
	L.R(card, 0, 0, 32, 32, "pe2")
	for y in 32:
		for x in 32:
			if hsh(x, y, 7) < 0.04:
				P(card, x, y, "pe1")
	var cprev = Vector2i(28, 27)
	var saved = PAINT
	PAINT = PackedByteArray()
	for a in range(1, 41):
		var ang = a * TAU / 48.0
		var p = Vector2i(int(16 + cos(ang) * 12.0), int(27 + sin(ang) * 3.0))
		pencil(card, cprev.x, cprev.y, p.x, p.y, 1300 + a, 0.6, ["b1", "b2", "b3"], 0, true)
		cprev = p
	PAINT = saved
	blend(card, scaled(icon, 2), 2, -2)
	for i in 32:
		P(card, i, 0, "ink")
		P(card, i, 31, "ink")
		P(card, 0, i, "ink")
		P(card, 31, i, "ink")
	save_sheet("card_dojo_compass", OUT_DOJO + "card_dojo_compass.png", [card], 0.0, Vector2i.ZERO, {"notes": "retrato 32x32 do cartão do gerador: o compasso na página com a roda a lápis azul."})

# ------------------------------------------------------------------ rasgo do crítico
func tear_all(bg: Image) -> void:
	var frames = []
	for q in 4:
		var full = tear_frame(bg, q)
		var fr: Image = L.blank(TEAR_RECT.size.x, TEAR_RECT.size.y)
		for y in TEAR_RECT.size.y:
			for x in TEAR_RECT.size.x:
				var a = full.get_pixel(TEAR_RECT.position.x + x, TEAR_RECT.position.y + y)
				var b = bg.get_pixel(TEAR_RECT.position.x + x, TEAR_RECT.position.y + y)
				if a != b:
					fr.set_pixel(x, y, a)
		frames.append(fr)
	save_sheet("dojo_tear", OUT_DOJO + "dojo_tear.png", frames, 0.0, Vector2i.ZERO,
		{"pos": [TEAR_RECT.position.x, TEAR_RECT.position.y], "durations_ms": TEAR_MS, "total_ms": 930,
		"notes": "só no golpe crítico e só no dojo. Quadros com duração própria (80, 300, 300, 250 ms) e depois some. Por cima do dojo_bg, por baixo de aparelhos, gente e números. Não cobre a zona do alvo."})

# ------------------------------------------------------------------ conferência
func compose_final(bg: Image, sg: Image, sh_: Dictionary) -> Image:
	var img: Image = bg.duplicate()
	var fr = func(id: String, q: int) -> Image:
		var e = REG[id]
		var s: Image = sh_[id]
		return s.get_region(Rect2i(q * int(e.frame_size[0]), 0, int(e.frame_size[0]), int(e.frame_size[1])))
	blend(img, fr.call("speed_bag_l1_wall_dojo", 0), P_SPEED.x - 24, P_SPEED.y)
	blend(img, fr.call("rope_l1_idle_dojo", 0), P_ROPE.x - 9, P_ROPE.y - 1)
	for y in range(BEAM_Y + 10, P_BAG.y + 2):
		P(img, P_BAG.x - 1, y, "ink")
		P(img, P_BAG.x + 2, y, "ink")
		P(img, P_BAG.x, y, "cream" if posmod(y, 3) else "br3")
		P(img, P_BAG.x + 1, y, "br3" if posmod(y, 3) else "cream")
	blend(img, fr.call("bag_l1_idle_dojo", 0), P_BAG.x - 20, P_BAG.y)
	var ring = compass_ring()
	blend(img, ring, P_COMP.x - ring.get_width() / 2, P_COMP.y - ring.get_height() / 2)
	var comp = compass_frame(0.0, 0)
	var items = []
	items.append([P_SIGN.y + 33, func(): blend(img, sg, P_SIGN.x - 1, P_SIGN.y - 1)])
	items.append([P_TREAD2.y, floor_obj.bind(img, fr.call("treadmill_l1_idle_dojo", 0), P_TREAD2, Vector2i(43, 41), 42.0)])
	items.append([P_DUMMY2.y, floor_obj.bind(img, fr.call("grappling_dummy_l1_rest_dojo", 0), P_DUMMY2, Vector2i(32, 27), 32.0)])
	items.append([P_KICK.y, floor_obj.bind(img, fr.call("kick_bag_l1_rest_dojo", 0), P_KICK, Vector2i(40, 25), 38.0)])
	items.append([P_COMP.y, floor_obj.bind(img, comp, P_COMP, COMP_PIV, 6.0)])
	items.append([P_COACH.y, person.bind(img, "coach_idle_gym", P_COACH, 0, false)])
	items.append([P_ST1.y, person.bind(img, "student_1", P_ST1, 1, true)])
	items.append([P_ST3.y, person.bind(img, "student_3", P_ST3, 2, true)])
	items.append([P_FIGHTER.y, person.bind(img, "fighter_idle_glove_l3_disc", P_FIGHTER, 0, false)])
	items.sort_custom(func(a, b): return a[0] < b[0])
	for it in items:
		it[1].call()
	return img

func equipment_board(sheets: Dictionary) -> void:
	var keys = sheets.keys()
	keys.sort()
	var z = 2
	var BW = 1900
	var b: Image = L.blank(BW, 2400)
	L.R(b, 0, 0, BW, 2400, "pe2")
	L.R(b, 0, 0, BW, 26, "ink")
	label(b, "FASE 10F - APARELHOS DO DOJO (37 FOLHAS, 2X): MESMO CONTRATO DAS _TEMPLE (QUADROS, FPS, PIVÔ). L0 GASTO E REMENDADO, L1 REFORÇADO.", 10, 9, "y1")
	var x = 10
	var y = 36
	var rowh = 0
	for k in keys:
		var s: Image = sheets[k]
		var sc = scaled(s, z)
		if x + sc.get_width() > BW - 10:
			x = 10
			y += rowh + 24
			rowh = 0
		L.R(b, x - 1, y - 1, sc.get_width() + 2, sc.get_height() + 2, "pe1")
		blend(b, sc, x, y)
		L.text(b, str(k).to_upper().replace("_", " "), x, y + sc.get_height() + 4, "d1", 1)
		x += maxi(sc.get_width(), L.text_w(str(k).to_upper())) + 18
		rowh = maxi(rowh, sc.get_height() + 10)
	# compasso e rasgo
	y += rowh + 34
	label(b, "O COMPASSO: PARADO (2) E TRAÇANDO (8 QUADROS, 1 VOLTA POR SEGUNDO), 2X", 10, y, "d1")
	var cs = Image.load_from_file(R + OUT_DOJO + "dojo_compass_draw.png") if not NO_ASSETS else null
	if cs != null:
		blend(b, scaled(cs, z), 10, y + 14)
	var ts = Image.load_from_file(R + OUT_DOJO + "dojo_tear.png") if not NO_ASSETS else null
	if ts != null:
		label(b, "RASGO DO CRÍTICO (4 QUADROS, SÓ A SOBREPOSIÇÃO), 2X", 10, y + 14 + COMP_FH * z + 10, "d1")
		L.R(b, 10, y + 28 + COMP_FH * z + 10, ts.get_width() * z, ts.get_height() * z, "br2")
		blend(b, scaled(ts, z), 10, y + 28 + COMP_FH * z + 10)
	b.crop(BW, mini(y + 28 + COMP_FH * z + 10 + 240 + 20, 2400))
	b.save_png(MOCK + "fase10f_dojo_aparelhos_final.png")
