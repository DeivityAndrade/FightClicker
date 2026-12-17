extends SceneTree
## Fase 11a (Diretor de Arte): ARTE FINAL da ARENA DO DOJO (palco da luta final). A amostra foi aprovada pelo dono
## (commit 4414df1a, make_amostra_fase11_arena_dojo.gd): o desenho é o MESMO (aprovado não mexe; as funções são cópia da amostra).
## Só muda: as peças saem soltas, uma por arquivo, e o brilho do R8 foi reforçado. PLACEHOLDER gerado por código, 100% original.
## Paleta: 45 cores + rampa pérola (pe0..pe3). Sem modulate, sem alfa parcial. Nada verde, sombra preta ou brasa dourada.
##
## Rodar de uma pasta temporária com project.godot vazio (nunca no projeto):
##   godot --headless --path <tmp> --script <repo>/tools/art/make_arte_fase11_arena_dojo.gd -- <repo>
## Grava em assets/sprites/dojo/arena/:
##   arena_dojo_bg.png           640x360, 1 quadro (fundo parado; o fio da lâmpada, o batente da porta e a sombra da esteirinha já estão nele)
##   arena_dojo_sign.png         92x86, a esteirinha (pivô 46,74 = pés em 346,318)
##   final_door_pencil.png       4 quadros de 112x150 (fechada, 1/3, emperrada em y 194, tranco), canto em (370,150); a luz no chão vem junto
##   arena_dojo_beams.png        640x360, os 3 feixes brancos do R1 (só os pixels do feixe, por cima de tudo)
##   arena_dojo_beam.png         1 feixe solto (80x290), pivô no topo (40,0), para varrer
##   fx_tap_spark.png            3 quadros 13x13 (estouro, anel, some), faísca creme do toque de luvas, pivô (6,6)
##                               (refeita após o QA B4 da 11a: a de 7x7 sumia na luva vermelha; agora tem contorno d1 de 1 px)
##   fx_emblem_glow.png          2 quadros 25x25 (brilho creme do símbolo no peito, R8; pulso)
## e docs/arte/mockups/fase11_arena_dojo_final.png (conferência). A lâmpada é o sprite `lamp` da garagem (quadro 0) em (320,62).

const W := 640
const H := 360
const FY := 254            # pé da parede / linha do chão (a porta da garagem fecha em y 253)
const VPX := 320.0
const VPY := 60.0          # ponto de fuga do assoalho (vista de cima de leve)
const WALL_X0 := 34
const WALL_X1 := 372       # a parede pintada termina aqui (antes de x 380)
const DOOR := Rect2i(382, 154, 82, 100)   # miolo x 382..463, y 154..253
const LAMP := Vector2i(320, 62)
const BULB := Vector2i(320, 104)
const POOL := Vector2(322, 319)
const PL := Vector2i(296, 318)   # discípulo (virado à direita)
const OP := Vector2i(346, 318)   # John (virado à esquerda)
const PE_NAMES := ["pe0", "pe1", "pe2", "pe3"]
const PE_HEX := ["c4cbcc", "dadfdc", "eaece6", "f9f8f1"]

const FW := 112
const FH := 104
const PIV := Vector2(56, 98)

var ROOT := "E:/Fightclicker/"
var L
var P
var M: Dictionary
var PAL := {}
var PAINT := PackedByteArray()

# ================================================================== util (mesmo traço do dojo, make_arte_fase10f_dojo.gd)
func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)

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

func Pp(img: Image, x: int, y: int, c) -> void:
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

func painted(x: int, y: int) -> bool:
	return inside(x, y) and PAINT[x + y * W] == 1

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

## traço de lápis com pressão, falhas e passada além da quina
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
		if p.x < 0 or p.y < 0 or p.x >= img.get_width() or p.y >= img.get_height():
			continue
		if not on_paint and img.get_width() == W and PAINT.size() > 0 and PAINT[p.x + p.y * W] == 1:
			continue
		var t = float(i) / maxf(tot - 1, 1)
		var pr = base + 0.42 * (vn1(i * 0.09, seed) - 0.5) * 2.0
		pr *= 0.65 + 0.35 * sin(clampf(t, 0.0, 1.0) * PI)
		if over > 0 and (i < over or i > tot - over):
			pr *= 0.55
		if vn1(i * 0.21, seed + 7) < 0.13:
			continue
		var c = ""
		if pr > 0.66:
			c = cols[0]
		elif pr > 0.4:
			c = cols[1]
		elif pr > 0.2:
			c = cols[2]
		if c != "":
			Pp(img, p.x, p.y, c)

func pencil_poly(img: Image, pts: Array, seed: int, base := 0.6, cols := ["g1", "g2", "g3"]) -> void:
	for i in pts.size() - 1:
		pencil(img, pts[i].x, pts[i].y, pts[i + 1].x, pts[i + 1].y, seed + i * 3, base, cols)

func hatch(img: Image, r: Rect2i, step: int, c: String, dens: float, seed: int, dir := 1) -> void:
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			if posmod(x * dir + y, step) != 0:
				continue
			if vn2(x * 0.15, y * 0.15, seed) * 1.4 - 0.2 < 1.0 - dens:
				continue
			if inside(x, y) and not painted(x, y):
				Pp(img, x, y, c)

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

func off_palette(img: Image) -> int:
	var n = 0
	for y in img.get_height():
		for x in img.get_width():
			var c = img.get_pixel(x, y)
			if c.a == 0.0:
				continue
			if c.a < 1.0 or not PAL.has(c.to_html(false).to_lower()):
				n += 1
	return n

func green_px(img: Image) -> int:
	var n = 0
	for y in img.get_height():
		for x in img.get_width():
			var k: String = name_at(img, x, y)
			if k.begins_with("gr"):
				n += 1
	return n

# ================================================================== perspectiva do assoalho
func hw(y: float) -> float:
	return 1.55 * (y - VPY)

func floor_x(X: float, y: float) -> float:
	## X = coordenada do mundo na linha do pé da parede (em px de tela em y = FY)
	return VPX + (X - VPX) * (y - VPY) / (FY - VPY)

# ================================================================== máscara da tinta
func build_paint() -> void:
	PAINT.resize(W * H)
	PAINT.fill(0)
	# parede: aguada que não chegou no topo nem na ponta esquerda; a direita termina reta no pilar (x 372)
	for x in range(WALL_X0 - 10, WALL_X1 + 1):
		var top = 84.0 + 22.0 * fbm1(x / 70.0, 41) + 3.0 * (vn1(x * 0.25, 42) - 0.5)
		for y in range(int(top) - 8, FY):
			var f = (y - top) / 10.0
			f = minf(f, (x - (WALL_X0 + 6.0 * fbm1(y / 18.0, 43))) / 10.0)
			f += 0.06 * (vn1(x * 0.33, 44) - 0.5) + 0.06 * (vn2(x * 0.5, y * 0.2, 45) - 0.5)
			if f > 0.12 or (f > -0.12 and vn2(x * 0.5, y * 0.3, 46) > 0.55 - f * 2.0):
				PAINT[x + y * W] = 1
	# chão: assoalho pintado embaixo dos lutadores; a aguada morre nas pontas (esquerda e embaixo da porta)
	for y in range(FY, H):
		for x in W:
			var u = (x - VPX) / hw(y)
			var lim_l = -0.82 + 0.1 * (fbm2(x / 20.0, y / 9.0, 47) - 0.5)
			var lim_r = 0.62 + 0.2 * clampf((y - FY) / 90.0, 0.0, 1.0) + 0.12 * (fbm2(x / 20.0, y / 9.0, 48) - 0.5)
			var s = minf(u - lim_l, lim_r - u) * 6.0
			s += 0.2 * (vn2(x * 0.08, y * 0.6, 49) - 0.5)
			if s > 0.1 or (s > -0.3 and vn2(x * 0.7, y * 0.2, 50) > 0.6 - s):
				PAINT[x + y * W] = 1

# ================================================================== o fundo (arena_dojo_bg)
func arena_bg() -> Image:
	var img: Image = L.blank(W, H)
	build_paint()
	# 1) papel pérola: o chão da página um tom abaixo
	for y in H:
		for x in W:
			var v = 0.9 - 0.5 * pow(absf(x - 340.0) / 360.0, 2.0) - 0.25 * pow(absf(y - 170.0) / 230.0, 2.0)
			if y > FY:
				v -= 0.2 * smoothstep(float(FY), 340.0, float(y))
			Pp(img, x, y, pick(["pe1", "pe2", "pe3"], v, x, y))
	for y in H:
		for x in W:
			var hh = hsh(x, y, 7)
			if hh < 0.005:
				sh(img, x, y, -1)
	# sombrinha da tinta no papel (pérola um passo abaixo, pontilhado)
	for y in H:
		for x in W:
			if PAINT[x + y * W] == 1:
				continue
			var near = 0
			for d in [Vector2i(3, 0), Vector2i(-3, 0), Vector2i(0, 3), Vector2i(0, -3), Vector2i(5, 2), Vector2i(-5, 2)]:
				if painted(x + d.x, y + d.y):
					near += 1
			if near > 0 and bay(x, y) < 0.18 * near:
				sh(img, x, y, -1)
	# 2) construção em azul: horizonte, fugas e grade da página (a mesma linguagem do dojo)
	pencil(img, 0, 200, 640, 200, 360, 0.5, ["b2", "b3", "b3"])
	for tx in [-300, -60, 140, 520, 720, 980]:
		pencil(img, int(VPX), int(VPY), tx, 400, 320 + tx, 0.36, ["b3", "b3", "pe0"])
	for zy in [272, 300, 338]:
		pencil(img, 0, zy, 640, zy, 350 + zy, 0.32, ["b3", "b3", "pe0"])
	for m in [[8, 200], [632, 200]]:
		pencil(img, m[0] - 4, m[1] - 4, m[0] + 4, m[1] + 4, 370, 0.8, ["b2", "b2", "b3"])
		pencil(img, m[0] - 4, m[1] + 4, m[0] + 4, m[1] - 4, 371, 0.8, ["b2", "b2", "b3"])
	sierra_right(img)
	# 3) parede: tábuas a lápis (passam da tinta para cima e para a direita, até a porta)
	for bi in range(-1, 40):
		var x = WALL_X0 + bi * 16
		if x > 600:
			continue
		var fade = 0.62 if x <= WALL_X1 else clampf(0.55 - (x - WALL_X1) / 300.0, 0.15, 0.5)
		if x > WALL_X1 and x >= DOOR.position.x - 2 and x <= DOOR.end.x + 2:
			continue
		pencil(img, x, 52 + int(hsh(bi, 1, 9) * 16), x, FY, 500 + bi, fade, ["g1", "g2", "g3"], 2)
	pencil(img, 10, FY, 630, FY, 542, 0.6, ["g1", "g2", "g3"], 6)
	pencil(img, 10, FY - 12, 640, FY - 12, 543, 0.42, ["g2", "g2", "g3"])
	hatch(img, Rect2i(474, 120, 70, 132), 4, "g3", 0.3, 551, -1)
	hatch(img, Rect2i(0, 90, 34, 160), 4, "g3", 0.35, 552, 1)
	# madeira pintada da parede: mais clara onde a lâmpada bate, escura embaixo (os lutadores leem sobre ela)
	var WALLW = ["br0", "br1", "br2", "br3", "cream"]
	for x in range(0, WALL_X1 + 1):
		for y in range(40, FY):
			if not painted(x, y):
				continue
			var bi = floori((x - WALL_X0) / 16.0)
			var bx = posmod(x - WALL_X0, 16)
			var dl = Vector2(x - BULB.x, (y - BULB.y - 18) * 1.25).length()
			var tone = 0.5 + (hsh(bi, 0, 22) - 0.5) * 0.2 + (vn2(bx * 0.25 + bi * 3.0, y * 0.045, 23) - 0.5) * 0.22
			tone += 0.24 * (1.0 - clampf(dl / 150.0, 0.0, 1.0)) - 0.06
			tone -= 0.2 * smoothstep(170.0, 244.0, float(y))     # o pé da parede fica no escuro: cabeça e luva leem
			var c = pick(WALLW, tone, x, y)
			if bx == 0:
				c = "br0" if y > 200 else "br1"
			elif bx == 1 and tone > 0.52:
				c = "cream" if tone > 0.66 else "br3"
			elif bx == 15:
				c = "br1"
			if y >= FY - 12:
				c = "br3" if y == FY - 12 else ("br0" if y >= FY - 2 else ("br1" if y >= FY - 7 else "br2"))
			if not painted(x - 1, y) or not painted(x + 1, y) or not painted(x, y - 1) or not painted(x, y + 1):
				if hsh(x, y, 560) < 0.75:
					c = "br1" if hsh(x, y, 561) < 0.5 else "br2"
			Pp(img, x, y, c)
	# nós da madeira (longe dos lutadores)
	for bi in range(0, 21):
		var kx = WALL_X0 + bi * 16 + 7
		var ky = int(96 + hsh(bi, 4, 25) * 90)
		if hsh(bi, 3, 25) < 0.45 and painted(kx, ky) and painted(kx, ky + 3):
			for p in [Vector2i(0, 0), Vector2i(-1, 1), Vector2i(1, 1), Vector2i(0, 2), Vector2i(0, -1), Vector2i(0, 3)]:
				Pp(img, kx + p.x, ky + p.y, "br1")
			Pp(img, kx, ky + 1, "br2")
	# o R azul do dojo (pintado, gasto), à esquerda, longe da luta
	var Rimg: Image = L.blank(30, 40)
	L.text(Rimg, "R", 0, 0, "b1", 5)
	for y in 40:
		for x in 30:
			if Rimg.get_pixel(x, y).a > 0.0 and hsh(x, y, 61) > 0.02 and painted(98 + x, 118 + y):
				Pp(img, 98 + x, 118 + y, "b2" if (y < 5 or (x < 5 and y < 34)) else "b1")
	for p in [Vector2i(104, 159), Vector2i(105, 161), Vector2i(124, 160), Vector2i(124, 163)]:
		Pp(img, p.x, p.y, "b1")
	# 4) pilares pintados: o da esquerda some em lápis no alto; o da direita é o fim da parede
	pillar(img, WALL_X0 - 8, WALL_X0 + 2, 96, FY + 2, 51)
	pillar(img, WALL_X1 - 10, WALL_X1, 88, FY + 2, 52)
	for x0 in [WALL_X0 - 8, WALL_X1 - 10]:
		pencil(img, x0, 50, x0, 98, 580 + x0, 0.6, ["g1", "g2", "g3"], 3, true)
		pencil(img, x0 + 10, 50, x0 + 10, 98, 581 + x0, 0.6, ["g1", "g2", "g3"], 3, true)
		hatch(img, Rect2i(x0 + 1, 56, 9, 34), 3, "g3", 0.5, 582 + x0, 1)
	# 5) assoalho: tábuas a lápis + aguada; poça de luz da lâmpada no meio
	for k in range(-30, 31):
		var X = VPX + k * 22.0 - 11.0
		var xa = int(floor_x(X, FY))
		var xb = int(floor_x(X, H))
		var u = (xa - VPX) / hw(FY)
		if absf(u) > 1.2:
			continue
		pencil(img, xa, FY, xb, H, 600 + k, 0.55 * clampf(1.3 - absf(u), 0.3, 1.0), ["g1", "g2", "g3"], 0)
	var WOOD = ["br0", "br1", "br2", "br3", "cream"]
	for y in range(FY + 1, H):
		var Zw = 7000.0 / (y - VPY)
		var jw = 7000.0 / (pow(y - VPY, 2.0) * 2.6)
		var ppx = 22.0 * (y - VPY) / (FY - VPY)
		for x in W:
			if not painted(x, y):
				continue
			var X = VPX + (x - VPX) * (FY - VPY) / (y - VPY)
			var kf = (X - VPX + 11.0) / 22.0
			var k = floori(kf)
			var fu = kf - k
			var sf = Zw / 2.6 + hsh(k, 0, 3) * 1.7
			var seg = floori(sf)
			var fz = sf - seg
			var tone = 0.4 + (hsh(k, seg, 5) - 0.5) * 0.2 + (vn2(fu * 2.5 + k * 13.0, Zw * 0.8, 9) - 0.5) * 0.18
			var dp = pow((x - POOL.x) / 92.0, 2.0) + pow((y - POOL.y) / 22.0, 2.0)
			tone += 0.2 * (1.0 - clampf(dp, 0.0, 1.0))
			tone -= 0.1 * clampf((y - 330.0) / 30.0, 0.0, 1.0)
			var c = pick(WOOD, tone, x, y)
			if fu * ppx < 1.0 or fz < jw:
				c = "br1"
			elif fu * ppx < 2.0 and tone > 0.48:
				c = "br3"
			if not painted(x - 1, y) or not painted(x + 1, y) or not painted(x, y - 1) or not painted(x, y + 1):
				if hsh(x, y, 570) < 0.75:
					c = "br1" if hsh(x, y, 571) < 0.5 else "br2"
			Pp(img, x, y, c)
	# luz amarela da lâmpada: a poça (y1 pontilhado no miolo, y2 só no centro) — a única luz quente da página
	for y in range(FY + 1, H):
		for x in range(200, 450):
			var dp = pow((x - POOL.x) / 80.0, 2.0) + pow((y - POOL.y) / 17.0, 2.0)
			if dp >= 1.0 or not painted(x, y):
				continue
			var k: String = name_at(img, x, y)
			if k == "br1":
				continue   # as juntas continuam desenhadas
			var b = bay(x, y)
			if dp < 0.22 and b < 0.3:
				Pp(img, x, y, "y2")
			elif dp < 0.55 and b < 0.34:
				Pp(img, x, y, "y1")
			elif b < 0.2 * (1.0 - dp) + 0.04:
				Pp(img, x, y, "y1" if k == "br3" or k == "cream" else "br3")
	# luz da lâmpada na parede: só um passo de rampa em volta do bulbo (sem anel de pontinhos)
	for y in range(BULB.y - 40, BULB.y + 60):
		for x in range(BULB.x - 50, BULB.x + 51):
			var d = Vector2(x - BULB.x, (y - BULB.y) * 1.1).length()
			if painted(x, y) and d < 46.0 and bay(x, y) < 0.55 * (1.0 - d / 46.0):
				var k: String = name_at(img, x, y)
				if k in ["br1", "br2", "br3"]:
					sh(img, x, y, 1)
	# 6) respingos e aparas na beira da tinta
	splatter(img)
	for s in [[54, 300], [598, 290], [470, 340], [150, 344]]:
		shaving(img, s[0], s[1])
	# 7) porta de enrolar a lápis: o batente e a caixa do rolo ficam no fundo; a folha é o sprite final_door_pencil
	door_frame(img)
	# 8) fio da lâmpada: sai do pivô e some no branco (pontilhado de grafite cada vez mais fraco)
	for y in range(46, LAMP.y + 1):
		var t = float(y - 46) / float(LAMP.y - 46)
		if bay(LAMP.x, y * 3) < 0.25 + 0.75 * t:
			Pp(img, LAMP.x, y, "g1" if t > 0.6 else ("g2" if t > 0.3 else "g3"))
	# 9) faixa do HUD (contrato das arenas: y 0..45 em ink)
	L.R(img, 0, 0, W, 46, "ink")
	return img

func pillar(img: Image, x0: int, x1: int, y0: int, y1: int, seed: int) -> void:
	var wdt = x1 - x0
	var ramp = ["br0", "br1", "br2", "br3"]
	for y in range(y0, y1):
		for x in range(x0, x1 + 1):
			var i = x - x0
			var c: String
			if y < y0 + 6 and hsh(x, y, seed) < float(y0 + 6 - y) / 6.0:
				continue   # o topo do pilar se desfaz em pincel seco
			if i == 0 or i == wdt:
				c = "br0"
			elif i == 1:
				c = "br3"
			else:
				var t = 0.55 + 0.3 * sin(float(i - 1) / float(wdt - 2) * PI) - 0.25
				t += (vn2(i * 0.9, y * 0.05, seed) - 0.5) * 0.35
				t -= 0.18 * smoothstep(180.0, 250.0, float(y))
				c = pick(ramp, t, x, y)
			Pp(img, x, y, c)
			PAINT[x + y * W] = 1
	for y in range(y1 - 8, y1 + 2):
		for x in range(x0 - 2, x1 + 3):
			var c = "g2"
			if y == y1 - 8 or y == y1 + 1 or x == x0 - 2 or x == x1 + 2:
				c = "g0"
			elif y == y1 - 7:
				c = "g3"
			elif y == y1:
				c = "g1"
			Pp(img, x, y, c)

func sierra_right(img: Image) -> void:
	## serras a lápis azul só no papel da direita (atrás da porta, abaixo do horizonte nada)
	for li in 2:
		var pts = []
		for x in range(380, W + 1, 3):
			var n = fbm1(x * (0.012 + li * 0.008), 451 + li)
			pts.append(Vector2i(x, int(196 - li * 4 - (18 - li * 6) * pow(maxf(n - 0.25, 0.0) / 0.75, 1.5) * 1.6)))
		pencil_poly(img, pts, 4510 + li * 10, 0.42 + li * 0.15, ["b3", "b3", "pe0"])
	pencil(img, 520, 92, 600, 92, 301, 0.5, ["b3", "b3", "pe0"], 4)
	for b in [[540, 80, 9], [560, 76, 12], [584, 82, 8]]:
		for a in range(1, 11):
			var a0 = PI - (a - 1) * PI / 10.0
			var a1 = PI - a * PI / 10.0
			pencil(img, int(b[0] + cos(a0) * b[2]), int(b[1] + 12 - sin(a0) * b[2] * 0.8), int(b[0] + cos(a1) * b[2]), int(b[1] + 12 - sin(a1) * b[2] * 0.8), 302 + a, 0.55, ["b2", "b3", "pe0"])

func splatter(img: Image) -> void:
	var n = 0
	var i = 0
	while n < 70 and i < 6000:
		i += 1
		var x = int(hsh(i, 0, 801) * W)
		var y = int(50 + hsh(i, 1, 801) * (H - 50))
		if painted(x, y) or (x > DOOR.position.x - 6 and x < DOOR.end.x + 6 and y < FY + 4):
			continue
		var near = false
		for d in [Vector2i(6, 0), Vector2i(-6, 0), Vector2i(0, 6), Vector2i(0, -6), Vector2i(10, 4), Vector2i(-10, -4)]:
			if painted(x + d.x, y + d.y):
				near = true
		if not near:
			continue
		var r = 0.6 + hsh(i, 2, 801) * 1.6
		for yy in range(int(y - r) - 1, int(y + r) + 2):
			for xx in range(int(x - r * 1.3) - 1, int(x + r * 1.3) + 2):
				var dd = pow((xx - x) / (r * 1.3), 2.0) + pow((yy - y) / r, 2.0)
				if dd <= 1.0 and inside(xx, yy) and not painted(xx, yy):
					var c = "br2"
					if dd < 0.3 and r > 1.4:
						c = "br3"
					if yy > y + r * 0.4:
						c = "br1"
					Pp(img, xx, yy, c)
		n += 1

func shaving(img: Image, x0: int, y0: int) -> void:
	var s: Image = L.blank(9, 6)
	for p in [[0, 4, "br2"], [1, 3, "br3"], [2, 2, "br3"], [3, 1, "cream"], [4, 1, "cream"], [5, 1, "br3"], [6, 2, "br3"], [7, 3, "br2"], [6, 4, "br2"], [5, 4, "br1"]]:
		Pp(s, p[0], p[1], p[2])
	L.stamp(img, s, x0, y0, true)

# ================================================================== a porta de enrolar a lápis
func door_frame(img: Image) -> void:
	var x0 = DOOR.position.x - 2
	var x1 = DOOR.end.x + 1
	# caixa do rolo (y 140..153) com hachura
	pencil_poly(img, [Vector2i(x0 - 4, 153), Vector2i(x0 - 4, 140), Vector2i(x1 + 4, 140), Vector2i(x1 + 4, 153), Vector2i(x0 - 4, 153)], 701, 0.7)
	hatch(img, Rect2i(x0 - 3, 141, x1 - x0 + 7, 12), 3, "g2", 0.55, 702, 1)
	pencil(img, x0 - 2, 143, x1 + 2, 143, 703, 0.5, ["g1", "g2", "g3"])
	# batentes (trilhos)
	for xx in [x0, x0 - 2, x1, x1 + 2]:
		pencil(img, xx, 153, xx, FY, 704 + xx, 0.72, ["g1", "g1", "g2"], 2)
	# soleira
	pencil(img, x0 - 6, FY + 1, x1 + 6, FY + 1, 708, 0.75, ["g1", "g1", "g2"], 3)
	pencil(img, x0 - 10, FY + 4, x1 + 10, FY + 4, 709, 0.4, ["g2", "g3", "g3"])

## Folha da porta (sprite final_door_pencil, 88x106; canto em (DOOR.x - 3, 150)). bottom = y de tela da borda de baixo.
const DOOR_ORG := Vector2i(379, 150)
func door_sheet(bottom: int, jolt := false) -> Image:
	var m: Image = L.blank(88, 106)
	var ox = DOOR_ORG.x
	var oy = DOOR_ORG.y
	var xa = DOOR.position.x - ox
	var xb = DOOR.end.x - 1 - ox
	var by = bottom - oy
	var top = DOOR.position.y - oy
	# vão aberto: papel claro (pérola + creme), a luz de fora entra no chão
	if by < FY - oy:
		for y in range(by + 1, FY - oy + 1):
			for x in range(xa, xb + 1):
				var t = float(y - by) / float(FY - oy - by + 1)
				Pp(m, x, y, pick(["cream", "pe2", "pe3"], 0.95 - 0.5 * t + 0.15 * absf(x - (xa + xb) / 2.0) / 40.0 * 0.0, x, y))
			Pp(m, xa, y, "g2")
			Pp(m, xb, y, "g2")
		# borda de baixo do vão (o chão lá fora) a lápis claro
		for x in range(xa, xb + 1):
			if hsh(x, 0, 731) > 0.3:
				Pp(m, x, FY - oy, "g3")
	# folha: papel com ripas horizontais em grafite, hachura de sombra perto do rolo e na borda
	var step = 6
	for y in range(top, by + 1):
		for x in range(xa, xb + 1):
			var c = "pe2" if bay(x, y) < 0.5 else "pe1"
			if y - top < 8 and posmod(x + y, 3) == 0:
				c = "g3"   # sombra do rolo
			Pp(m, x, y, c)
	var yy = by - 2
	var i = 0
	while yy > top:
		pencil(m, xa + 1, yy, xb - 1, yy, 740 + i * 7 + bottom, 0.6, ["g1", "g2", "g3"])
		if yy + 2 <= by:
			pencil(m, xa + 2, yy + 2, xb - 2, yy + 2, 741 + i * 7, 0.3, ["g2", "g3", "g3"])
		yy -= step
		i += 1
	# borda de baixo (cantoneira) e puxador
	pencil(m, xa, by, xb, by, 760 + bottom, 0.85, ["g0", "g1", "g1"], 0, true)
	pencil(m, xa, by - 1, xb, by - 1, 761 + bottom, 0.55, ["g1", "g2", "g3"], 0, true)
	var hx = (xa + xb) / 2
	pencil_poly(m, [Vector2i(hx - 5, by - 2), Vector2i(hx - 5, by - 5), Vector2i(hx + 5, by - 5), Vector2i(hx + 5, by - 2)], 762, 0.75, ["g0", "g1", "g2"])
	# contorno lateral
	pencil(m, xa, top, xa, by, 770, 0.75, ["g1", "g1", "g2"])
	pencil(m, xb, top, xb, by, 771, 0.75, ["g1", "g1", "g2"])
	if bottom < FY - 1:
		# emperrada: a folha entortou de leve à direita (a ponta direita 2 px mais baixa) e marcas de esforço
		for x in range(xb - 14, xb + 1):
			var d = int((x - (xb - 14)) / 7)
			if d > 0:
				Pp(m, x, by + d, "g1")
		if jolt:
			for p in [Vector2i(xa - 3, by - 2), Vector2i(xa - 4, by), Vector2i(xb + 3, by - 1), Vector2i(xb + 4, by + 1)]:
				Pp(m, p.x, p.y, "g2")
	return m

func door_at(img: Image, bottom: int, jolt := false) -> void:
	var s := door_sheet(bottom, jolt)
	blend(img, s, DOOR_ORG.x, DOOR_ORG.y + (1 if jolt else 0))

## luz que entra pelo vão aberto e deita no papel do chão (pérola mais clara, sem cor)
func door_spill(img: Image, bottom: int) -> void:
	var h = FY - bottom
	if h <= 2:
		return
	for y in range(FY + 2, mini(FY + 2 + int(h * 0.7), H)):
		var t = float(y - FY - 2) / maxf(h * 0.7, 1.0)
		for x in range(DOOR.position.x - int(t * 10), DOOR.end.x + int(t * 16)):
			if inside(x, y) and not painted(x, y) and bay(x, y) < 0.6 * (1.0 - t):
				Pp(img, x, y, "pe3")

# ================================================================== a esteirinha (o sinal do dojo, mesma arte na escala da luta)
## Redesenho do sign_img() do dojo (44x36) a 1,6x: esteira de palha gasta, dois pés lisos marcados, poste velho com amarração
## desfiada na altura do punho, lasca nova no topo, farpas no chão. Sem cor da escola, luva, faixa, nome ou rosto.
## Os pés são postos debaixo dos pés do John (feet = x dos dois pés na tela, em y 318).
const SIGN_ORG := Vector2i(300, 244)   # canto do sprite arena_dojo_sign (92x86); spot = (346,318)
func sign_big(feet: Array) -> Image:
	var m: Image = L.blank(92, 86)
	var y0 = 310 - SIGN_ORG.y
	var y1 = 326 - SIGN_ORG.y
	# poste (atrás, à direita do John): x 376..384 de tela, do topo y 252 até a esteira
	var px0 = 375 - SIGN_ORG.x
	var px1 = 384 - SIGN_ORG.x
	for y in range(252 - SIGN_ORG.y, y0 + 2):
		for x in range(px0, px1 + 1):
			var c = "br1"
			if x == px0 + 1 or x == px0 + 2:
				c = "br2"
			elif x == px0 + 3 and hsh(x, y, 5) < 0.6:
				c = "br2"
			elif x == px1:
				c = "br0"
			Pp(m, x, y, c)
	# amarração desfiada na altura do punho (guarda do John: luvas em y ~258..266)
	for y in range(262 - SIGN_ORG.y, 274 - SIGN_ORG.y):
		for x in range(px0, px1 + 1):
			Pp(m, x, y, "cream" if posmod(x + y, 3) != 0 else "br3")
	for q in [[-1, 263], [-2, 265], [-1, 268], [-2, 271], [10, 266], [11, 268], [10, 270]]:
		Pp(m, px0 + q[0], q[1] - SIGN_ORG.y, "cream")
	for q in [[0, 265], [0, 266], [1, 266], [0, 267], [0, 269], [1, 270]]:
		Pp(m, px0 + q[0], q[1] - SIGN_ORG.y, "br1")
	# lasca nova no topo
	var ty = 252 - SIGN_ORG.y
	for q in [[5, 0, "y1"], [6, 0, "y1"], [6, 1, "y1"], [7, 1, "cream"], [5, 1, "ink"], [5, 2, "ink"], [4, 3, "ink"], [6, 2, "cream"]]:
		Pp(m, px0 + q[0], ty + q[1], q[2])
	for q in [[7, 0], [8, 0], [8, 1]]:
		m.set_pixel(px0 + q[0], ty + q[1], Color(0, 0, 0, 0))
	# esteira (trapézio no chão, vista quase de lado)
	for y in range(y0, y1 + 1):
		var t = float(y - y0) / float(y1 - y0)
		var xa = int(lerpf(20.0, 12.0, t))
		var xb = int(lerpf(86.0, 90.0, t))
		for x in range(xa, xb + 1):
			var c = "br3" if y % 2 == 0 else "y0"
			if posmod(x * 2 + y * 3, 9) == 0:
				c = "br3"
			if y == y0 or y == y1 or x <= xa or x >= xb:
				c = "br1"
			elif y == y0 + 1:
				c = "br2"
			elif y == y1 - 1:
				c = "br2"
			Pp(m, x, y, c)
	# os dois pés gastos (lisos e escuros), polido no meio onde o pé gira
	for f in feet:
		var cx = float(f) - SIGN_ORG.x
		var cy = float(318 - SIGN_ORG.y)
		for y in range(y0 + 1, y1):
			for x in range(int(cx) - 9, int(cx) + 10):
				var d = pow((x - cx) / 7.5, 2.0) + pow((y - cy) / 3.2, 2.0)
				if d < 1.0:
					Pp(m, x, y, "br2")
				if d < 0.3:
					Pp(m, x, y, "br3")
		Pp(m, int(cx) + 2, int(cy) - 1, "cream")
		Pp(m, int(cx) + 3, int(cy) - 1, "cream")
	# arranhões novos e farpas frescas
	for q in [[44, 321], [45, 321], [46, 322], [66, 324], [67, 324], [30, 323]]:
		Pp(m, q[0], q[1] - SIGN_ORG.y, "br1")
	for q in [[70, 312], [77, 314], [58, 313], [84, 316]]:
		Pp(m, q[0], q[1] - SIGN_ORG.y, "y1")
	# canto da frente desfiado
	for q in [[12, y1], [13, y1], [12, y1 - 1]]:
		m.set_pixel(q[0], q[1], Color(0, 0, 0, 0))
	for q in [[11, y1 + 1], [14, y1 + 1], [10, y1]]:
		Pp(m, q[0], q[1], "br3")
	return L.outlined(m)

func foot_xs(fr: Image, flip: bool, foot: Vector2i) -> Array:
	## x de tela do miolo de cada sapato (2 grupos de colunas opacas nas 3 linhas de baixo do quadro)
	var f: Image = L.flipped(fr) if flip else fr
	var px := (FW - 1 - int(PIV.x)) if flip else int(PIV.x)
	var cols := []
	for x in FW:
		var on := false
		for y in range(int(PIV.y) - 3, int(PIV.y) + 1):
			if f.get_pixel(x, y).a > 0.0:
				on = true
		cols.append(on)
	var groups := []
	var start := -1
	for x in FW + 1:
		var on: bool = x < FW and cols[x]
		if on and start < 0:
			start = x
		elif not on and start >= 0:
			groups.append((start + x - 1) / 2.0)
			start = -1
	var out := []
	for g in groups:
		out.append(int(round(foot.x - px + g)))
	return out

# ================================================================== efeitos (R1, toques, R8)
## 3 feixes brancos do R1 (os das vinhetas da fase 10, só a cor): cone de pérola/branco pontilhado e a mancha no chão
func beams(img: Image, xs: Array) -> void:
	for bx in xs:
		var top = Vector2(bx + (bx - 320) * 0.4, 46)
		var spot = Vector2(bx, 322)
		for y in range(46, 336):
			var t = (y - top.y) / (spot.y - top.y)
			var cx = lerpf(top.x, spot.x, t)
			var hwd = lerpf(5.0, 34.0, clampf(t, 0.0, 1.0))
			for x in range(int(cx - hwd), int(cx + hwd) + 1):
				if not inside(x, y):
					continue
				var e = absf(x - cx) / hwd
				if y < 330 and bay(x, y) < 0.26 * (1.0 - e) + (0.1 if e > 0.86 else 0.03):
					Pp(img, x, y, "white" if t < 0.5 else "pe3")
		for y in range(310, 336):
			for x in range(int(spot.x - 40), int(spot.x + 41)):
				var d = pow((x - spot.x) / 38.0, 2.0) + pow((y - spot.y) / 9.0, 2.0)
				if d < 1.0 and inside(x, y) and bay(x, y) < 0.5 * (1.0 - d) + 0.12:
					var k: String = name_at(img, x, y)
					Pp(img, x, y, "pe3" if k.begins_with("pe") or k == "" else ("cream" if k in ["br3", "y0", "y1", "cream"] else "br3"))

## faísca creme do toque de luvas (7x7): branco no miolo, creme nos raios, contorno g1 (nunca preto)
func spark(img: Image, cx: int, cy: int, big := true) -> void:
	var pts = [[0, 0, "white"], [1, 0, "cream"], [-1, 0, "cream"], [0, 1, "cream"], [0, -1, "cream"]]
	if big:
		pts += [[2, 0, "cream"], [-2, 0, "cream"], [0, 2, "cream"], [0, -2, "cream"], [3, 0, "pe2"], [-3, 0, "pe2"], [0, 3, "pe2"], [0, -3, "pe2"], [1, 1, "pe3"], [-1, -1, "pe3"], [1, -1, "pe3"], [-1, 1, "pe3"]]
	for p in pts:
		Pp(img, cx + p[0], cy + p[1], p[2])

## brilho creme em volta do símbolo no peito (R8): anel pontilhado creme, miolo pérola
func glow(img: Image, cx: int, cy: int, r: float) -> void:
	for y in range(int(cy - r) - 1, int(cy + r) + 2):
		for x in range(int(cx - r) - 1, int(cx + r) + 2):
			var d = Vector2(x - cx, y - cy).length() / r
			if d < 1.0 and d > 0.55 and bay(x, y) < 0.45 * (1.0 - d) + 0.1:
				Pp(img, x, y, "cream" if d > 0.8 else "pe3")

# ================================================================== personagens (lógica de make_amostra_fase11_john_v2.gd)
const PATCH := {
	"up": [[5, 2, "t"], [6, 2, "T"], [5, 3, "t"], [6, 3, "T"], [7, 3, "t"]],
	"diag": [[6, 2, "t"], [7, 2, "T"], [6, 3, "t"], [7, 3, "T"], [8, 3, "t"]],
	"side": [[8, 3, "t"], [9, 3, "T"], [8, 4, "t"], [9, 4, "T"], [8, 5, "t"]],
	"diagdown": [[6, 4, "t"], [7, 4, "T"], [6, 5, "t"], [7, 5, "T"], [6, 6, "t"]],
	"down": [[5, 7, "t"], [6, 7, "T"], [5, 8, "t"], [6, 8, "T"], [7, 8, "t"]],
}
const V2_HEAD_SIDE := [
	"........hHH...",
	"....HHhHhHHH..",
	"..HHhGhhHhHH..",
	".HGhhGhhGhHHG.",
	".GGHGHHGGHHHHH",
	"GJGGHHHsSSSl..",
	"GGJGGHSbbbbl..",
	"GJGEEsSSsesl..",
	"GGJEsEsssSsl..",
	".GGEEsSssssll.",
	"GGGGsssSsssss.",
	"..GSZZsZSZZs..",
	"...SZZYZsmZs..",
	"....SZYZZZs...",
	".....SZZZs....",
]
const V2_FACES_SIDE := {
	"normal": {},
	"bite": {6: "GGJGGHSsSbbl..", 7: "GJGEEsSbbxsl..", 12: "...SZZYZxWWx..", 13: "....SZYZZxx..."},
	"smile": {7: "GJGEEsSSsxsl..", 12: "...SZZYZsZxs..", 13: "....SZYZxxs..."},
}

func v2_build() -> Dictionary:
	var o: Dictionary = P.identidade("primeiro")
	o.merge({"glove": "old", "glove_ramp": ["r0", "r1", "r2"],
		"hair": ["g0", "g1"], "brow": "d1",
		"head_side": V2_HEAD_SIDE, "faces_side": V2_FACES_SIDE,
		"head_legend_extra": {"P": "white", "W": "white", "G": "g2", "J": "g3", "Z": "g1", "Y": "g2"},
		"shoulder": 1.10, "hip_w": 1.14, "belly": 1.6,
		"arm_r": [3.4, 2.5, 2.6, 1.8], "leg_r": [4.6, 3.3, 2.9, 1.7]}, true)
	var b: Dictionary = P.build(o)
	for k in P.GLOVES_MAPS:
		var rows: Array = P.glove_rows(k, "old")
		var nr := []
		for r in rows:
			nr.append((r as String).replace("t", "M").replace("T", "M"))
		for q in PATCH[k]:
			var s: String = nr[q[1]]
			if s[q[0]] in ["M", "L", "D"]:
				nr[q[1]] = s.substr(0, q[0]) + q[2] + s.substr(q[0] + 1)
		b._glove_cache["%s|old" % k] = nr
	return b

func aged(p: Dictionary) -> Dictionary:
	var q := p.duplicate()
	q["hip"] = q.hip + V(0, 1)
	q["top"] = q.top + V(0, 1)
	if q.has("head"):
		q["head"] = q.head + V(0, 1)
	for k in ["sf", "sb"]:
		if q.has(k):
			q[k] = q[k] + V(0, 1)
	q["toef"] = q.get("toef", V(15, -1)) + V(2, 0)
	q["toeb"] = q.get("toeb", V(-3, -1)) + V(-2, 0)
	return q

func fpose(o := {}) -> Dictionary:
	var p := {"hip": V(0, -37), "top": V(2, -61), "toef": V(15, -1), "toeb": V(-3, -1)}
	for k in o:
		p[k] = o[k]
	return p

func hands(id: String, i: int) -> Array:
	var h: Dictionary = M.sprites[id].hands[i]
	return [V(h.hand_front[0], h.hand_front[1]), V(h.hand_back[0], h.hand_back[1])]

func idle_pose(i: int, face := "normal") -> Dictionary:
	var ps := [fpose({"head": V(5, -71)}), fpose({"top": V(2, -62), "head": V(5, -72)})]
	var p: Dictionary = ps[i]
	var hh := hands("fight_player_idle", i)
	p["hf"] = hh[0]; p["hb"] = hh[1]; p["face"] = face
	return p

func gesture_pose(i: int) -> Dictionary:
	var base := {"hip": V(0, -37), "top": V(2, -61), "toef": V(15, -1), "toeb": V(-3, -1), "head": V(5, -71)}
	var q := [
		{"hf": V(16, -59), "hb": V(12, -61)}, {}, {}, {"hf": V(18, -62), "hb": V(11, -57)},
		{"hf": V(20, -65), "hb": V(15, -52), "far_glove_front": true},
		{"hf": V(17, -59), "hb": V(15, -52), "far_glove_front": true, "tap": true},
		{"hf": V(19, -62), "hb": V(15, -52), "far_glove_front": true},
		{"hf": V(17, -59), "hb": V(15, -52), "far_glove_front": true, "tap": true},
	]
	var p := base.duplicate()
	p.merge(q[i], true)
	return p

func put_fighter(dst: Image, fr: Image, foot: Vector2i, flip: bool) -> void:
	var f: Image = L.flipped(fr) if flip else fr
	var px := (FW - 1 - int(PIV.x)) if flip else int(PIV.x)
	dst.blend_rect(f, Rect2i(0, 0, FW, FH), Vector2i(foot.x - px, foot.y - int(PIV.y)))

func fighter_shadow(img: Image, x: int, rx: float) -> void:
	shade_ellipse(img, x, PL.y + 1, rx, 3.0, -1)

# ================================================================== HUD de luta (o padrão do jogo; só os nomes e retratos mudam)
func png(rel: String) -> Image:
	var p := ROOT + rel
	if not FileAccess.file_exists(p):
		return null
	return P.load_png(p)

func hud(im: Image, john_portrait: Image) -> void:
	L.R(im, 0, 0, 640, 46, "ink")
	var pp := png("assets/sprites/fight/portrait_player_disc.png")
	L.panel(im, 5, 5, 36, 36, "d2", "g0", "ink")
	if pp != null:
		im.blend_rect(pp, Rect2i(0, 0, mini(34, pp.get_width()), mini(34, pp.get_height())), Vector2i(6, 6))
	L.text(im, "VOCÊ", 46, 6, "cream")
	L.panel(im, 46, 16, 236, 12, "d1", "d2", "ink")
	L.R(im, 48, 18, 170, 8, "gr2")
	L.R(im, 48, 18, 170, 2, "gr3")
	L.panel(im, 599, 5, 36, 36, "d2", "g0", "ink")
	im.blend_rect(john_portrait, Rect2i(0, 0, 34, 34), Vector2i(600, 6))
	L.text_right(im, "JOHN BULLET", 594, 6, "cream")
	L.panel(im, 358, 16, 236, 12, "d1", "d2", "ink")
	L.R(im, 360 + 232 - 190, 18, 190, 8, "r2")
	L.R(im, 360 + 232 - 190, 18, 190, 2, "r3")
	L.R(im, 292, 4, 56, 32, "d1")
	L.text_center(im, "52", 320, 14, "white", 2)

func john_portrait(fr: Image) -> Image:
	## recorte provisório do rosto do quadro de guarda (o retrato 32x32 de verdade é do Artista de Personagens)
	var f: Image = L.flipped(fr)
	var px := FW - 1 - int(PIV.x)
	var m: Image = L.blank(34, 34)
	L.R(m, 0, 0, 34, 34, "d2")
	for y in 34:
		L.R(m, 0, y, 34, 1, "d2" if y < 22 else "d1")
	var head_x := px - 5
	var head_y := int(PIV.y) - 72
	m.blend_rect(f, Rect2i(head_x - 17, head_y - 12, 34, 34), Vector2i.ZERO)
	return m

# ================================================================== prancha
func titulo(img: Image, s: String, x: int, y: int, c := "cream") -> void:
	L.text(img, s, x, y, c, 1, "ink")

func frame_box(img: Image, x: int, y: int, w: int, h: int) -> void:
	L.R(img, x - 1, y - 1, w + 2, 1, "g0"); L.R(img, x - 1, y + h, w + 2, 1, "g0")
	L.R(img, x - 1, y - 1, 1, h + 2, "g0"); L.R(img, x + w, y - 1, 1, h + 2, "g0")

func put(dst: Image, src: Image, x: int, y: int) -> void:
	dst.blit_rect(src, Rect2i(Vector2i.ZERO, src.get_size()), Vector2i(x, y))
	frame_box(dst, x, y, src.get_width(), src.get_height())


# ================================================================== peças finais (soltas)
const OUT := "assets/sprites/dojo/arena/"
const DOOR_SPR := Rect2i(370, 150, 112, 150)   # canto (370,150): folha + vão + luz que deita no chão
const DOOR_BOTTOMS := [FY - 1, FY - 1 - 33, 194, 194]

## quadro da porta: a luz no chão (depende do vão) + a folha; recortado de uma camada 640x360 transparente
func door_final(q: int) -> Image:
	var lay: Image = L.blank(W, H)
	door_spill(lay, DOOR_BOTTOMS[q])
	door_at(lay, DOOR_BOTTOMS[q], q == 3)
	return lay.get_region(DOOR_SPR)

## 1 feixe solto, vertical, para o motor varrer (mesmo pontilhado dos 3 do R1, só branco e pérola)
func beam_single() -> Image:
	var m: Image = L.blank(80, 290)
	for y in 276:
		var t = float(y) / 276.0
		var hwd = lerpf(5.0, 34.0, t)
		for x in range(int(40 - hwd), int(40 + hwd) + 1):
			var e = absf(x - 40) / hwd
			if bay(x, y) < 0.26 * (1.0 - e) + (0.1 if e > 0.86 else 0.03):
				Pp(m, x, y, "white" if t < 0.5 else "pe3")
	for y in range(264, 290):
		for x in 80:
			var d = pow((x - 40) / 38.0, 2.0) + pow((y - 276) / 9.0, 2.0)
			if d < 1.0 and bay(x, y) < 0.5 * (1.0 - d) + 0.12:
				Pp(m, x, y, "pe3")
	return m

## Faísca do toque (QA 11a B4): tem de ler NA HORA em 1x sobre a luva vermelha e a madeira. 13x13, pivô (6,6).
## Miolo branco, raios creme/pérola e contorno d1 de 1 px (escuro, mas não preto-sombra). Sem dourado, sem verde.
## 0 = estouro (estrela de 4 pontas longa + diagonais curtas), 1 = anel (círculo aberto com 4 pontas), 2 = some (pontos soltos).
const SPARK_N := 13
func _spark_outline(m: Image) -> Image:
	var o: Image = L.blank(SPARK_N, SPARK_N)
	for y in SPARK_N:
		for x in SPARK_N:
			if m.get_pixel(x, y).a > 0.0:
				continue
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var q = Vector2i(x, y) + d
				if q.x >= 0 and q.y >= 0 and q.x < SPARK_N and q.y < SPARK_N and m.get_pixel(q.x, q.y).a > 0.0:
					Pp(o, x, y, "d1")
					break
	blend(o, m, 0, 0)
	return o

func spark_frames() -> Array:
	var c := 6
	# 0: estouro
	var a: Image = L.blank(SPARK_N, SPARK_N)
	for k in range(-5, 6):
		var col = "white" if absi(k) <= 2 else ("cream" if absi(k) <= 4 else "pe2")
		Pp(a, c + k, c, col)
		Pp(a, c, c + k, col)
	for p in [Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(1, 1)]:
		Pp(a, c + p.x, c + p.y, "white")
		Pp(a, c + p.x * 2, c + p.y * 2, "pe3")
		Pp(a, c + p.x * 3, c + p.y * 3, "cream")
	# 1: anel aberto (raio 4) com 4 pontas curtas e o miolo já apagando
	var b: Image = L.blank(SPARK_N, SPARK_N)
	for y in SPARK_N:
		for x in SPARK_N:
			var d = Vector2(x - c, y - c).length()
			if d > 3.5 and d < 4.6:
				Pp(b, x, y, "pe3" if (x + y) % 2 == 0 else "cream")
	for p in [Vector2i(0, -1), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(1, 0)]:
		Pp(b, c + p.x * 5, c + p.y * 5, "white")
		Pp(b, c + p.x * 6, c + p.y * 6, "cream")
	Pp(b, c, c, "pe3")
	# 2: some (4 pontos nas diagonais, mais longe, e as pontas no fim)
	var e: Image = L.blank(SPARK_N, SPARK_N)
	for p in [Vector2i(-4, -4), Vector2i(4, -4), Vector2i(-4, 4), Vector2i(4, 4)]:
		Pp(e, c + p.x, c + p.y, "cream")
	for p in [Vector2i(0, -6), Vector2i(0, 6), Vector2i(-6, 0), Vector2i(6, 0)]:
		Pp(e, c + p.x, c + p.y, "pe3")
	return [_spark_outline(a), _spark_outline(b), _spark_outline(e)]

## brilho do símbolo (R8), REFORÇADO sobre a amostra: anel creme mais cheio, miolo pérola e 4 raios brancos curtos
func glow_frame(r: float, rays: int) -> Image:
	var m: Image = L.blank(25, 25)
	var c := 12
	for y in 25:
		for x in 25:
			var d = Vector2(x - c, y - c).length() / r
			if d >= 1.0:
				continue
			if d > 0.62 and bay(x, y) < 0.75 * (1.0 - d) + 0.22:
				Pp(m, x, y, "cream" if d > 0.82 else "pe3")
			elif d > 0.3 and d <= 0.62 and bay(x, y) < 0.18:
				Pp(m, x, y, "pe3")
	for k in range(1, rays + 1):
		for p in [Vector2i(0, -1), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(1, 0)]:
			Pp(m, c + p.x * (int(r) + k - 1), c + p.y * (int(r) + k - 1), "white" if k == 1 else "pe3")
	return m

func strip(frames: Array) -> Image:
	var f0: Image = frames[0]
	var s: Image = L.blank(f0.get_width() * frames.size(), f0.get_height())
	for i in frames.size():
		s.blit_rect(frames[i], Rect2i(Vector2i.ZERO, f0.get_size()), Vector2i(i * f0.get_width(), 0))
	return s

func diff_layer(a: Image, b: Image) -> Image:
	var o: Image = L.blank(a.get_width(), a.get_height())
	for y in a.get_height():
		for x in a.get_width():
			if a.get_pixel(x, y) != b.get_pixel(x, y):
				o.set_pixel(x, y, b.get_pixel(x, y))
	return o

func check(nome: String, im: Image) -> void:
	print("%s %dx%d: fora da paleta = %d, verde = %d" % [nome, im.get_width(), im.get_height(), off_palette(im), green_px(im)])

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		ROOT = args[0].trim_suffix("/") + "/"
	var base: String = get_script().resource_path.get_base_dir()
	L = load(base + "/pixel_lib.gd").new()
	P = load(base + "/personagem_lib.gd").new(L)
	L.add_ramp(["st2", "st3", "pe0", "pe1", "pe2", "pe3"], ["", "", PE_HEX[0], PE_HEX[1], PE_HEX[2], PE_HEX[3]])
	for k in L.PAL_HEX:
		PAL[str(L.PAL_HEX[k]).to_lower()] = k
	for i in 4:
		PAL[PE_HEX[i]] = PE_NAMES[i]
	M = JSON.parse_string(FileAccess.get_file_as_string(ROOT + "assets/sprites/manifest.json"))
	DirAccess.make_dir_recursive_absolute(ROOT + OUT)

	var b2 := v2_build()
	var john_idle: Image = P.fight_frame(b2, aged(idle_pose(0)), "v2 idle", Vector2i(FW, FH), PIV)
	var disc_idle: Image = png("assets/sprites/fight/fight_player_idle_disc.png").get_region(Rect2i(0, 0, FW, FH))
	var feet := foot_xs(john_idle, true, OP)
	print("pés do John em y 318: ", feet)

	# fundo: o mesmo da amostra + a sombra da esteirinha assada (como o dojo_bg)
	var bg := arena_bg()
	shade_ellipse(bg, 350, 320, 40.0, 5.0, -1)
	var sign := sign_big(feet)
	var doors := []
	for q in 4:
		doors.append(door_final(q))
	var lamp: Image = png("assets/sprites/garage/lamp.png").get_region(Rect2i(0, 0, 29, 48))
	var sparks := spark_frames()
	var glows := [glow_frame(11.0, 2), glow_frame(9.0, 1)]
	var beam1 := beam_single()

	# os 3 feixes do R1: só os pixels que o feixe muda (sobre a cena da porta fechada, sem ninguém)
	var r1_base: Image = bg.duplicate()
	blend(r1_base, doors[0], DOOR_SPR.position.x, DOOR_SPR.position.y)
	blend(r1_base, lamp, LAMP.x - 14, LAMP.y)
	blend(r1_base, sign, SIGN_ORG.x, SIGN_ORG.y)
	var r1: Image = r1_base.duplicate()
	beams(r1, [196, 320, 452])
	var beams3 := diff_layer(r1_base, r1)

	for pair in [["arena_dojo_bg", bg], ["arena_dojo_sign", sign], ["final_door_pencil", strip(doors)], ["arena_dojo_beams", beams3],
			["arena_dojo_beam", beam1], ["fx_tap_spark", strip(sparks)], ["fx_emblem_glow", strip(glows)]]:
		check(pair[0], pair[1])
		(pair[1] as Image).save_png(ROOT + OUT + pair[0] + ".png")

	# conferência: a luta montada só com as peças gravadas (fundo + porta emperrada + lâmpada + esteirinha + lutadores + HUD)
	var fight: Image = bg.duplicate()
	blend(fight, doors[2], DOOR_SPR.position.x, DOOR_SPR.position.y)
	blend(fight, lamp, LAMP.x - 14, LAMP.y)
	blend(fight, sign, SIGN_ORG.x, SIGN_ORG.y)
	fighter_shadow(fight, PL.x - 2, 16.0)
	put_fighter(fight, disc_idle, PL, false)
	fighter_shadow(fight, OP.x + 2, 18.0)
	put_fighter(fight, john_idle, OP, true)
	var r8: Image = fight.duplicate()
	blend(r8, glows[0], PL.x + 4 - 12, PL.y - 48 - 12)
	hud(fight, john_portrait(john_idle))
	var r1_full: Image = r1_base.duplicate()
	blend(r1_full, beams3, 0, 0)
	L.R(r1_full, 0, 0, W, 46, "ink")
	check("luta montada", fight)

	var PW := 1610
	var img: Image = L.blank(PW, 2100)
	L.R(img, 0, 0, PW, 2100, "d1")
	L.text(img, "FASE 11A - ARENA DO DOJO, ARTE FINAL (IGUAL À AMOSTRA APROVADA). MONTADA SÓ COM AS PEÇAS GRAVADAS EM ASSETS/SPRITES/DOJO/ARENA/", 16, 10, "white", 1, "ink")
	titulo(img, "1. LUTA 1X COM O HUD (PORTA EMPERRADA EM Y 194)", 16, 28, "y1")
	put(img, fight, 16, 42)
	titulo(img, "2. R1: OS 3 FEIXES (ARENA_DOJO_BEAMS) SOBRE A PORTA FECHADA", 672, 28, "y1")
	put(img, r1_full, 672, 42)
	titulo(img, "3. LUTA 2X", 16, 418, "y1")
	put(img, scaled(fight, 2), 16, 432)
	var y := 432 + 720 + 16
	titulo(img, "4. PORTA 2X (4 QUADROS) / FEIXE SOLTO / FAÍSCA 4X (ESTOURO, ANEL, SOME) / BRILHO R8 4X E NO PEITO 3X", 16, y, "y1")
	var x := 16
	for q in 4:
		var c: Image = bg.get_region(DOOR_SPR)
		c.blend_rect(doors[q], Rect2i(Vector2i.ZERO, DOOR_SPR.size), Vector2i.ZERO)
		put(img, scaled(c, 2), x, y + 14)
		x += 224 + 8
	var bb: Image = L.blank(80, 290)
	L.R(bb, 0, 0, 80, 290, "br1")
	blend(bb, beam1, 0, 0)
	put(img, bb, x, y + 14)
	x += 88
	for s in sparks:
		var sp: Image = L.blank(SPARK_N, SPARK_N)
		L.R(sp, 0, 0, SPARK_N, SPARK_N, "r1")
		blend(sp, s, 0, 0)
		put(img, scaled(sp, 4), x, y + 14 + (sparks.find(s) % 2) * 0)
		x += 58
	for g in glows:
		var gg: Image = L.blank(25, 25)
		L.R(gg, 0, 0, 25, 25, "g0")
		blend(gg, g, 0, 0)
		put(img, scaled(gg, 4), x, y + 14)
		x += 108
	put(img, scaled(r8.get_region(Rect2i(262, 236, 80, 96)), 3), x, y + 14)
	# 5. o toque em 1x: sem e com a faísca (QA 11a B4), no quadro do toque do gesto, ponto (OP.x - 16, OP.y - 56)
	y += 14 + 300 + 16
	var john_tap: Image = P.fight_frame(b2, aged(gesture_pose(5)), "v2 toque", Vector2i(FW, FH), PIV)
	var tap_base: Image = bg.duplicate()
	blend(tap_base, doors[2], DOOR_SPR.position.x, DOOR_SPR.position.y)
	blend(tap_base, lamp, LAMP.x - 14, LAMP.y)
	blend(tap_base, sign, SIGN_ORG.x, SIGN_ORG.y)
	fighter_shadow(tap_base, PL.x - 2, 16.0)
	put_fighter(tap_base, disc_idle, PL, false)
	fighter_shadow(tap_base, OP.x + 2, 18.0)
	put_fighter(tap_base, john_tap, OP, true)
	hud(tap_base, john_portrait(john_idle))
	var TAP := Vector2i(OP.x - 16, OP.y - 56)
	titulo(img, "5. O TOQUE EM 1X (TAMANHO REAL): SEM A FAÍSCA / COM O ESTOURO (QUADRO 0). AO LADO, OS 3 QUADROS EM 1X E EM 3X NO PONTO DO TOQUE", 16, y, "y1")
	put(img, tap_base, 16, y + 14)
	var with0: Image = tap_base.duplicate()
	blend(with0, sparks[0], TAP.x - 6, TAP.y - 6)
	put(img, with0, 672, y + 14)
	var cx := 1328
	for q in 3:
		var f: Image = tap_base.duplicate()
		blend(f, sparks[q], TAP.x - 6, TAP.y - 6)
		var cr: Image = f.get_region(Rect2i(TAP.x - 30, TAP.y - 22, 60, 60))
		put(img, cr, cx, y + 14 + q * 120)
		put(img, scaled(cr.get_region(Rect2i(16, 8, 34, 34)), 3), cx + 70, y + 14 + q * 120)
	var used := y + 14 + 360 + 16
	img = img.get_region(Rect2i(0, 0, PW, used))
	img.save_png(ROOT + "docs/arte/mockups/fase11_arena_dojo_final.png")
	print("ok: arte final gravada")
	quit()
