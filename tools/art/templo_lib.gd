extends RefCounted
## Fase 9c1 (Diretor de Arte): desenho do TEMPLO NA MONTANHA (local 5), comum à amostra e à arte final.
## PLACEHOLDER gerado por código, 100% original (nada de templo de filme ou de outro jogo).
## Usado por tools/art/make_amostra_fase9c1_templo.gd (mockups da amostra) e tools/art/make_arte_fase9c1_templo.gd (sprites do jogo).
##
## Cena = camadas (de trás para a frente): céu, cirros (andam), cordilheira longe, cordilheira perto, mar de nuvens de trás,
## paredão da cachoeira + encosta de mata com araucárias, vale (buraco nas nuvens com o rio), mar de nuvens da frente, névoa (anda),
## cachoeira (anima), pássaros (animam), terraço (chão, parapeito, ruína com arco, pilares, viga), objetos do Osmar (vagas),
## lampiões, bandeirolas e bandeira (animam), vaga-lumes (noite), gente.
## Paleta: a do jogo + 1 rampa nova só do templo, "ds" (céu do entardecer): ds0 6b3f78, ds1 a8587e, ds2 d86f6e, ds3 f6a35e.
## Ciclo do dia (direcao-visual.md §48): 6 horas-chave, cada uma um jogo de camadas na paleta; a troca é por dither ordenado
## (máscaras temple_dither_00..16), nunca por modulate.

const W := 640
const H := 360
const VPX := 320.0
const VPY := -28.0
const FLOOR_Y := 220
const BEAM_Y := 26
const PAR_TOP := 196
const NFR := 48
const ALVO := Rect2i(273, 150, 98, 142)
const PIL_L := Vector2i(146, 183)      # x0..x1 dos pilares (fuste)
const PIL_R := Vector2i(457, 494)
const ARCH_C := Vector2(80.0, 142.0)   # arco da ruína (centro do semicírculo), vão x 42..118
const ARCH_RI := 38.0
const ARCH_RO := 46.0
const HOLE := Vector2(246.0, 186.0)    # buraco nas nuvens (vale com o rio)
const HOLE_R := Vector2(30.0, 9.0)
const FALL_X := 225                    # cachoeira
const FALL_Y0 := 76
const FALL_Y1 := 183
const GAP_REPAIR := Vector2i(404, 436) # parapeito quebrado, remendado com madeira nova
const GAP_STAIRS := Vector2i(538, 571) # saída da escadaria antiga
const LAMPS := [206, 434]
const POLE_X := 606

# pontos de gente (iguais aos do complexo)
const P_FIGHTER := Vector2i(303, 272)
const P_BAG := Vector2i(336, 183)
const P_COACH := Vector2i(196, 236)
const GPIV := Vector2i(22, 67)
const CUR_LOOK := ["skin_1", "copper", "purple"]

# Textos pintados [ROT]
const TXT_CARVE := "OSMAR"

# Horas-chave do ciclo do dia (ids iguais aos do data/temple.json → day_cycle; ordem do ciclo).
# sk = 8 cores do escuro ao claro; tudo que está longe usa índices dessa lista (perspectiva aérea).
# disc: "sun" / "moon" / "none"; g1/g2 = brilho perto/longe do astro; dark = degraus de escuro na frente (0 dia, 1 madrugada,
# 2 noite: troca de cor dentro da paleta, ver night()); shd = comprimento da sombra (0 = sem sombra); sdx = direção da sombra
# (px de x por px de y); lit = o sol esquenta o chão; mist = densidade da névoa; city = luzes lá embaixo (0..2).
const ORDER := ["dawn", "morning", "noon", "afternoon", "sunset", "night"]
const HOURS := {
	"dawn": {"pt": "MADRUGADA", "sk": ["ink", "b0", "b1", "p0", "ds0", "ds1", "ds2", "ds3"], "sun": Vector2(34, 214),
		"disc": "none", "g1": 1.4, "g2": 2.4, "rays": false, "rim": "ds1", "lamps": true, "top": 0.55, "hor": 2.7,
		"stars": 46, "valley": ["ink", "d1", "gr0"], "water": ["b1", "p1", "ds1", "ds2", "ds3"], "dark": 1, "shd": 0.0,
		"sdx": 0.0, "lit": false, "mist": 1.8, "birds": false, "ff": false, "city": 1},
	"morning": {"pt": "MANHÃ", "sk": ["ink", "b0", "b1", "st1", "b2", "b3", "white", "y2"], "sun": Vector2(66, 128),
		"disc": "sun", "g1": 2.3, "g2": 1.2, "rays": true, "rim": "white", "lamps": false, "top": 3.9, "hor": 5.6,
		"stars": 0, "valley": ["gr0", "gr1", "gr2"], "water": ["b2", "b3", "st3", "white", "white"], "dark": 0, "shd": 0.62,
		"sdx": 0.85, "lit": true, "mist": 1.3, "birds": true, "ff": false, "city": 0},
	"noon": {"pt": "MEIO-DIA", "sk": ["ink", "b0", "b1", "b2", "b2", "b3", "st3", "white"], "sun": Vector2(300, -70),
		"disc": "none", "g1": 0.0, "g2": 0.7, "rays": false, "rim": "white", "lamps": false, "top": 3.0, "hor": 5.5,
		"stars": 0, "valley": ["gr1", "gr2", "gr3"], "water": ["b2", "b3", "st3", "white", "white"], "dark": 0, "shd": 0.16,
		"sdx": -0.1, "lit": true, "mist": 0.5, "birds": true, "ff": false, "city": 0},
	"afternoon": {"pt": "TARDE", "sk": ["b0", "b1", "b2", "b3", "st3", "cream", "y1", "y2"], "sun": Vector2(568, 70),
		"disc": "sun", "g1": 2.0, "g2": 1.1, "rays": false, "rim": "y1", "lamps": false, "top": 2.5, "hor": 4.4,
		"stars": 0, "valley": ["gr0", "gr1", "gr2"], "water": ["b2", "st3", "cream", "white", "y2"], "dark": 0, "shd": 0.42,
		"sdx": -1.0, "lit": true, "mist": 0.8, "birds": true, "ff": false, "city": 0},
	"sunset": {"pt": "PÔR DO SOL", "sk": ["b0", "p0", "ds0", "ds1", "ds2", "ds3", "y1", "y2"], "sun": Vector2(420, 134),
		"disc": "sun", "g1": 2.3, "g2": 1.2, "rays": true, "rim": "ds3", "lamps": true, "top": 0.55, "hor": 5.0,
		"stars": 26, "valley": ["d1", "gr0", "d2"], "water": ["ds1", "g3", "cream", "white", "y2"], "dark": 0, "shd": 0.66,
		"sdx": -0.85, "lit": true, "mist": 1.0, "birds": true, "ff": false, "city": 1},
	"night": {"pt": "NOITE", "sk": ["ink", "d1", "b0", "st0", "b1", "st1", "b2", "b3"], "sun": Vector2(506, 62),
		"disc": "moon", "g1": 1.3, "g2": 0.6, "rays": false, "rim": "st2", "lamps": true, "top": 0.35, "hor": 2.5,
		"stars": 110, "valley": ["ink", "d1", "gr0"], "water": ["b0", "b1", "st1", "st2", "b3"], "dark": 2, "shd": 0.5,
		"sdx": -0.7, "lit": false, "mist": 0.9, "birds": false, "ff": true, "city": 2},
}
# compatibilidade com a amostra aprovada
const ALIAS := {"tarde": "sunset", "manha": "morning"}

var R := ""
var MOCK := ""
var L
var MAN := {}
var HR := {}
var SK: Array = []
var SUN := Vector2.ZERO
var HOUR := ""

# camadas da hora atual
var LY := {}

func setup(repo: String) -> void:
	R = repo.replace("\\", "/").trim_suffix("/") + "/"
	MOCK = R + "docs/arte/mockups/"
	L = load(R + "tools/art/pixel_lib.gd").new()
	L.add_ramp(["p0", "ds0", "ds1", "ds2", "ds3", "y1", "y2"], ["", "6b3f78", "a8587e", "d86f6e", "f6a35e", "", ""])
	var f := FileAccess.open(R + "assets/sprites/manifest.json", FileAccess.READ)
	MAN = JSON.parse_string(f.get_as_text())
	f.close()

# ================================================================== util
func set_hour(h: String) -> void:
	h = ALIAS.get(h, h)
	HOUR = h
	HR = HOURS[h]
	SK = HR.sk
	SUN = HR.sun
	_casters = []

func load_png(p: String) -> Image:
	var im := Image.load_from_file(p)
	im.convert(Image.FORMAT_RGBA8)
	return im

func blend(dst: Image, src: Image, x: int, y: int) -> void:
	dst.blend_rect(src, Rect2i(Vector2i.ZERO, src.get_size()), Vector2i(x, y))

func scaled(src: Image, k: int) -> Image:
	var s: Image = src.duplicate()
	s.resize(src.get_width() * k, src.get_height() * k, Image.INTERPOLATE_NEAREST)
	return s

func bayer(x: int, y: int) -> float:
	return (L.BAYER[posmod(y, 4)][posmod(x, 4)] + 0.5) / 16.0

func hsh(x: int, y: int, s: int) -> float:
	var n: int = (x * 374761393 + y * 668265263 + s * 982451653) & 0x7fffffff
	n = ((n ^ (n >> 13)) * 1274126177) & 0x7fffffff
	n = n ^ (n >> 16)
	return float(n % 10000) / 10000.0

func vn(x: float, s: int) -> float:
	var i := int(floor(x))
	var f := x - i
	f = f * f * (3.0 - 2.0 * f)
	return lerpf(hsh(i, 0, s), hsh(i + 1, 0, s), f)

func vn2(x: float, y: float, s: int) -> float:
	var ix := int(floor(x))
	var iy := int(floor(y))
	var fx := x - ix
	var fy := y - iy
	fx = fx * fx * (3.0 - 2.0 * fx)
	fy = fy * fy * (3.0 - 2.0 * fy)
	var a := lerpf(hsh(ix, iy, s), hsh(ix + 1, iy, s), fx)
	var b := lerpf(hsh(ix, iy + 1, s), hsh(ix + 1, iy + 1, s), fx)
	return lerpf(a, b, fy)

func fbm(x: float, s: int) -> float:
	return vn(x, s) * 0.55 + vn(x * 2.1, s + 1) * 0.3 + vn(x * 4.3, s + 2) * 0.15

## índice (float) na lista SK -> cor, com Bayer só na borda entre duas faixas
func qc(s: float, x: int, y: int) -> Color:
	var i := int(floor(s))
	var fr := s - i
	var t := clampf((fr - 0.5) * 2.2 + 0.5, 0.0, 1.0)
	if t > bayer(x, y):
		i += 1
	return L.col(SK[clampi(i, 0, SK.size() - 1)])

func P(img: Image, x: int, y: int, c) -> void:
	L.P(img, x, y, c)

func shade_px(img: Image, x: int, y: int, n: int) -> void:
	if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height():
		return
	var c := img.get_pixel(x, y)
	if c.a > 0.0:
		img.set_pixel(x, y, L.shade(c, n))

const MINI := {
	"O": ["###", "#.#", "#.#", "#.#", "###"], "S": ["###", "#..", "###", "..#", "###"],
	"M": ["#...#", "##.##", "#.#.#", "#...#", "#...#"], "A": [".#.", "#.#", "###", "#.#", "#.#"],
	"R": ["##.", "#.#", "##.", "#.#", "#.#"], "P": ["##.", "#.#", "##.", "#..", "#.."],
}

func label(img: Image, s: String, x: int, y: int, c := "white") -> void:
	L.text(img, s, x, y, c, 1, "ink")

# ================================================================== céu
func sky_s(x: float, y: float) -> float:
	var t := clampf((y - 10.0) / 175.0, 0.0, 1.0)
	var s: float = HR.top + (HR.hor - HR.top) * pow(t, 1.3)
	var d := Vector2((x - SUN.x) / 1.7, y - SUN.y).length()
	s += HR.g1 * exp(-pow(d / 30.0, 2.0)) + HR.g2 * exp(-pow(d / 115.0, 2.0))
	return s

func make_sky() -> Image:
	var img: Image = L.blank(W, H)
	for y in H:
		for x in W:
			var s := sky_s(x, y)
			# raios do sol (crepusculares), bem sutis, só acima do sol
			if HR.rays and y < SUN.y - 6:
				var ang := atan2(y - SUN.y, x - SUN.x)
				var ray := 0.5 + 0.5 * sin(ang * 26.0 + 3.0 * vn(ang * 6.0, 95))
				var d := Vector2(x - SUN.x, y - SUN.y).length()
				s += 0.45 * (ray - 0.5) * exp(-d / 260.0) * clampf((SUN.y - y) / 30.0, 0.0, 1.0)
			img.set_pixel(x, y, qc(s, x, y))
	# estrelas: no alto escuro (pôr do sol, madrugada) ou no céu todo (noite)
	var ns: int = HR.stars
	for i in ns:
		var x := int(hsh(i, 1, 71) * W)
		var y := 12 + int(pow(hsh(i, 2, 71), 1.4) * (150.0 if HOUR == "night" else 60.0))
		var lim := 2.2 if HOUR == "night" else (1.7 if HOUR == "dawn" else 1.4)
		if sky_s(x, y) < lim and Vector2(x - SUN.x, y - SUN.y).length() > 22.0:
			var c := "white" if i % 3 == 0 else ("st3" if HOUR == "night" else "p2")
			if HOUR == "night" and i % 5 == 1:
				c = "b3"
			P(img, x, y, c)
			# as mais fortes ganham cruzinha
			if HOUR == "night" and i % 9 == 0:
				for o in [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]:
					P(img, x + o.x, y + o.y, "b2")
	# estrela-d'alva na madrugada, baixa a leste
	if HOUR == "dawn":
		P(img, 118, 92, "white")
		for o in [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]:
			P(img, 118 + o.x, 92 + o.y, "ds2")
	if HR.disc == "sun":
		var sr := 11.0 if HOUR == "sunset" else 9.0
		for y in range(int(SUN.y - sr - 2), int(SUN.y + sr + 2)):
			for x in range(int(SUN.x - sr - 2), int(SUN.x + sr + 2)):
				var d := Vector2(x + 0.5 - SUN.x, y + 0.5 - SUN.y).length()
				if d <= sr - 1.0:
					P(img, x, y, "y2")
				elif d <= sr:
					P(img, x, y, "y1" if HOUR != "morning" else "y2")
	elif HR.disc == "moon":
		# lua cheia com mares (manchas) e borda fria
		var mr := 8.0
		for y in range(int(SUN.y - mr - 1), int(SUN.y + mr + 2)):
			for x in range(int(SUN.x - mr - 1), int(SUN.x + mr + 2)):
				var d := Vector2(x + 0.5 - SUN.x, y + 0.5 - SUN.y).length()
				if d > mr:
					continue
				var c := "white"
				var mare := vn2(x * 0.45, y * 0.45, 73)
				if mare > 0.62:
					c = "st3"
				if mare > 0.8:
					c = "st2"
				if d > mr - 1.0:
					c = "st3" if x < SUN.x else "white"
				P(img, x, y, c)
	return img

## cirros: faixas finas iluminadas por baixo; imagem periódica em x (anda 1 px a cada 8 quadros)
func make_cirrus() -> Image:
	var img: Image = L.blank(W, H)
	var list := [[60, 52, 70, 2.0], [250, 40, 95, 2.5], [470, 58, 80, 2.0], [560, 88, 60, 1.5], [150, 96, 55, 1.5],
		[340, 78, 70, 2.0], [420, 104, 46, 1.5], [20, 120, 40, 1.0], [600, 30, 60, 1.5], [300, 118, 40, 1.0]]
	for cl in list:
		var cx: float = cl[0]
		var cy: float = cl[1]
		var hl: float = cl[2]
		var th: float = cl[3]
		for dx in range(int(-hl), int(hl) + 1):
			var f := 1.0 - pow(dx / hl, 2.0)
			if f <= 0.0:
				continue
			var xx := posmod(int(cx) + dx, W)
			if vn(xx * 0.18, int(cx)) < 0.3:
				continue
			var tk := th * sqrt(f)
			var sl := -dx * 0.06   # leve inclinação
			for dy in range(-3, 4):
				var yy := int(round(cy + dy + sl))
				if absf(dy) > tk:
					continue
				var s := sky_s(xx, yy) + (1.1 if dy >= 0 else 0.45) + 0.5 * f
				img.set_pixel(xx, yy, qc(s, xx, yy))
	return img

# ================================================================== montanhas (serra: picos de granito, domos, araucárias)
## features: [cx, altura, meia-largura, expoente]; expoente < 1 = domo/dedo arredondado, > 1 = pico agudo
func ridge2(feats: Array, base: float, amp: float, freq: float, seed: int) -> Array:
	var rg := PackedFloat32Array()
	rg.resize(W)
	var own := PackedInt32Array()
	own.resize(W)
	for x in W:
		var n := 0.0
		var a := 1.0
		var f := freq
		var tot := 0.0
		for o in 4:
			n += a * (1.0 - absf(2.0 * vn(x * f, seed + o) - 1.0))
			tot += a
			a *= 0.5
			f *= 2.1
		var y := base - amp * n / tot
		var ow := -1
		for i in feats.size():
			var p: Array = feats[i]
			var u := absf(x - float(p[0])) / float(p[2])
			if u < 1.0:
				var fy := base - float(p[1]) * pow(1.0 - u, float(p[3])) + 2.0 * (vn(x * 0.4, seed + 7) - 0.5)
				if fy < y:
					y = fy
					ow = i
		rg[x] = y
		own[x] = ow
	return [rg, own]

func paint_mtn(img: Image, rd: Array, feats: Array, o: Dictionary) -> void:
	var rg: PackedFloat32Array = rd[0]
	var own: PackedInt32Array = rd[1]
	var y_end: int = o.get("y_end", 200)
	for x in W:
		var r: float = rg[x]
		var slope: float = rg[clampi(x + 3, 0, W - 1)] - rg[clampi(x - 3, 0, W - 1)]
		for y in range(int(ceil(r)), y_end):
			var dd := y - r
			var right: bool
			if own[x] >= 0:
				var p: Array = feats[own[x]]
				var ax: float = float(p[0]) + o.get("axis_n", 4.0) * (vn(y * 0.1, int(p[0])) - 0.5) + 3.0 * (vn(y * 0.5, int(p[0]) + 1) - 0.5) + (y - r) * 0.08 * (1.0 if hsh(int(p[0]), 0, 3) > 0.5 else -1.0)
				right = x > ax
			else:
				right = slope > 0.0
			var lit := right == (SUN.x > x)
			var s: float = o.base + (o.lit if lit else o.shadow)
			# manchas de água escorrida no granito (verticais) e veios
			var st := vn(x * 0.55, o.seed)
			if st > 0.66 and dd > 2.0:
				s -= o.get("streak", 0.5) * (1.0 if lit else 0.3)
			s += o.get("strata", 0.25) * (vn2(x * 0.25, y * 0.12, o.seed + 1) - 0.5)
			if dd < 1.0:
				s += o.rim if lit else o.rim * 0.3
			elif dd < o.get("rim_w", 2.0) and lit:
				s += o.rim * 0.45
			var hz := clampf((y - o.haze0) / float(o.haze1 - o.haze0), 0.0, 1.0)
			s = lerpf(s, sky_s(x, y) - 0.3, hz * o.get("haze_k", 0.8))
			img.set_pixel(x, y, qc(s, x, y))

func make_far() -> Array:
	# A: serra bem longe, quase cor do céu
	var a: Image = L.blank(W, H)
	var fa := [[96, 26, 40, 0.75], [520, 34, 18, 0.55]]
	paint_mtn(a, ridge2(fa, 150.0, 16.0, 0.018, 11), fa, {"base": 3.55, "lit": 0.45, "shadow": -0.1, "rim": 1.2,
		"haze0": 132, "haze1": 166, "seed": 21, "strata": 0.15, "streak": 0.2, "haze_k": 0.6})
	# B: serra do meio com o "dedo" de granito e domos
	var b: Image = L.blank(W, H)
	var fb := [[348, 66, 13, 0.45], [372, 40, 30, 0.7], [452, 30, 34, 0.6], [585, 52, 42, 0.62], [40, 40, 46, 0.7]]
	paint_mtn(b, ridge2(fb, 168.0, 24.0, 0.022, 31), fb, {"base": 2.5, "lit": 0.85, "shadow": -0.25, "rim": 2.0,
		"haze0": 142, "haze1": 178, "seed": 41, "strata": 0.3, "streak": 0.45})
	return [a, b]

func araucaria(img: Image, x: int, yb: int, h: int, c) -> void:
	## silhueta de araucária: tronco reto e fino, copa em guarda-chuva (topo reto e largo, fundo em taça)
	var top := yb - h
	var w := maxi(2, int(h * 0.45))
	var ch := maxi(2, int(h * 0.32))
	for r in ch:
		var ww := int(round(w * (1.0 - pow(float(r) / ch, 1.6) * 0.75)))
		L.R(img, x - ww, top + r, ww * 2 + 1, 1, c)
	# topo recortado (tufos)
	for k in range(-w, w + 1, 2):
		if hsh(x + k, yb, 99) > 0.4:
			P(img, x + k, top - 1, c)
	for y in range(top + ch, yb + 1):
		P(img, x, y, c)

## paredão de granito da cachoeira (esquerda) e a encosta de mata (direita)
var MID_RG := PackedFloat32Array()

func make_mid() -> Image:
	var img: Image = L.blank(W, H)
	var rg := PackedFloat32Array()
	rg.resize(W)
	var own := PackedInt32Array()
	own.resize(W)
	for x in W:
		var y := 260.0
		var ow := -1
		# domo do paredão: topo arredondado em 206,50, face direita a pique até as nuvens
		if x <= 212:
			var yy := 68.0 + pow((212.0 - x) / 170.0, 2.0) * 104.0
			if yy < y:
				y = yy
				ow = 0
		elif x < 276:
			var yy := 68.0 + pow((x - 212.0) / 62.0, 2.2) * 112.0
			if yy < y:
				y = yy
				ow = 0
		# encosta da direita, com mata
		var yr := 122.0 + pow(maxf(0.0, 640.0 - x) / 160.0, 1.4) * 60.0
		if yr < y:
			y = yr
			ow = 1
		y += 2.0 * (vn(x * 0.3, 77) - 0.5)
		rg[x] = y
		own[x] = ow
	MID_RG = rg
	var feats := [[194, 0, 1, 1.0], [700, 0, 1, 1.0]]
	paint_mtn(img, [rg, own], feats, {"base": 0.85, "lit": 1.15, "shadow": -0.1, "rim": 3.4, "rim_w": 3.0,
		"haze0": 150, "haze1": 186, "seed": 61, "strata": 0.45, "streak": 0.45, "y_end": 200, "haze_k": 0.6, "axis_n": 14.0})
	# mata: copas escuras no pé do paredão e cobrindo a encosta da direita
	var v: Array = HR.valley
	for x in W:
		var r: float = rg[x]
		var forest_top := 150.0 + 6.0 * (vn(x * 0.15, 81) - 0.5)
		if x > 430:
			forest_top = r + 3.0
		for y in range(int(maxf(forest_top, r + 1.0)), 200):
			var n := vn2(x * 0.35, y * 0.5, 82)
			var c: String = v[0]
			if n > 0.55:
				c = v[1]
			if n > 0.8 and (x > 300) == (SUN.x > 300):
				c = v[2]
			var hz := clampf((y - 168.0) / 22.0, 0.0, 1.0)
			if hz > bayer(x, y) * 1.4:
				continue
			P(img, x, y, c)
		# borda de cima da mata: copas redondinhas, acesas do lado do sol
		var ft := int(maxf(forest_top, r + 1.0))
		if hsh(x / 3, 0, 83) > 0.4:
			P(img, x, ft - 1, v[0])
		elif (x > 300) == (SUN.x > 300) or x > 430:
			P(img, x, ft, SK[4] if x > 430 else v[1])
	# araucárias recortadas no céu: no alto do paredão e na crista da direita
	for x in range(120, 200, 9):
		if hsh(x, 1, 84) > 0.35:
			araucaria(img, x + int(hsh(x, 2, 84) * 4), int(rg[x]) + 2, 7 + int(hsh(x, 3, 84) * 6), SK[0])
	for x in range(462, 640, 6):
		if hsh(x, 4, 84) > 0.45:
			var ax := x + int(hsh(x, 5, 84) * 4)
			araucaria(img, ax, int(rg[clampi(ax, 0, W - 1)]) + 3, 5 + int(pow(hsh(x, 6, 84), 2.0) * 9), SK[0])
	# araucárias menores no pé do paredão, saindo das copas
	for x in range(10, 300, 13):
		if hsh(x, 7, 84) > 0.5:
			araucaria(img, x, 152 + int(hsh(x, 8, 84) * 6), 6 + int(hsh(x, 9, 84) * 4), v[0])
	# janelas de sítio acesas na encosta da direita (noite/madrugada)
	if HR.city > 0:
		var sit := [[486, 150], [522, 140], [548, 158], [579, 132], [604, 148], [622, 127], [507, 166]]
		for i in (sit.size() if HR.city >= 2 else 3):
			P(img, sit[i][0], sit[i][1], "y1" if i % 2 else "y0")
	return img

func pine(img: Image, x: int, yb: int, h: int, c) -> void:
	for r in h:
		var hw := int(floor(r * 0.45))
		L.R(img, x - hw, yb - h + r, hw * 2 + 1, 1, c)
	P(img, x, yb + 1, c)

# ================================================================== mar de nuvens e vale
func in_hole(x: float, y: float, grow := 1.0) -> bool:
	return pow((x - HOLE.x) / (HOLE_R.x * grow), 2.0) + pow((y - HOLE.y) / (HOLE_R.y * grow), 2.0) < 1.0

func billow_rows(k0: int, k1: int) -> Image:
	var img: Image = L.blank(W, H)
	var rows_y := [161.0, 166.0, 172.0, 179.0, 187.0, 196.0, 206.0, 217.0]
	var rows_r := [5.0, 6.5, 8.5, 10.5, 12.5, 15.0, 17.0, 19.0]
	for k in range(k0, k1):
		var r: float = rows_r[k]
		var sp := r * 1.5
		var x := -r - hsh(k, 0, 5) * sp
		var i := 0
		while x < W + r:
			var cx := x + (hsh(i, k, 6) - 0.5) * r * 0.7
			var cy: float = rows_y[k] + (hsh(i, k, 7) - 0.5) * 3.0
			var rx := r * (1.2 + hsh(i, k, 8) * 0.4)
			var ry := r * (0.8 + hsh(i, k, 9) * 0.3)
			if not in_hole(cx, cy, 1.2):
				billow(img, cx, cy, rx, ry, 3.25 - k * 0.04, 2.2 + k * 0.08)
				# carocinho em cima (topo de couve-flor)
				if hsh(i, k, 10) > 0.4:
					billow(img, cx + (hsh(i, k, 11) - 0.5) * rx, cy - ry * 0.55, rx * 0.5, ry * 0.55, 3.45 - k * 0.04, 2.1)
			x += sp
			i += 1
	return img

func billow(img: Image, cx: float, cy: float, rx: float, ry: float, base: float, span: float) -> void:
	var sdir := clampf((SUN.x - cx) / 90.0, -1.0, 1.0)
	var near = exp(-pow((cx - SUN.x) / 80.0, 2.0)) * HR.g1 / 2.3
	for y in range(int(cy - ry) - 1, int(cy + ry) + 2):
		for x in range(int(cx - rx) - 1, int(cx + rx) + 2):
			if x < 0 or x >= W or y < 0 or y >= H:
				continue
			var nx := (x + 0.5 - cx) / rx
			var ny := (cy - y - 0.5) / ry
			var rr := nx * nx + ny * ny
			if rr > 1.0:
				continue
			var lum := 0.72 * ny + 0.38 * nx * sdir + 0.05
			var s = base + span * lum + 1.3 * near * clampf(ny + 0.2, 0.0, 1.0)
			if ny < -0.15:
				s -= 0.7
			# borda de cima acesa (fio de luz)
			if rr > 0.78 and ny > 0.2 and nx * sdir > -0.3:
				s += 0.8
			img.set_pixel(x, y, qc(s, x, y))

func make_sea_body() -> Image:
	var img: Image = L.blank(W, H)
	for y in range(166, 226):
		for x in W:
			if in_hole(x, y):
				continue
			var s = 2.9 + 0.3 * (vn2(x * 0.08, y * 0.2, 13) - 0.5) + 0.8 * exp(-pow((x - SUN.x) / 90.0, 2.0)) * HR.g1 / 2.3
			img.set_pixel(x, y, qc(s, x, y))
	return img

## o vale lá embaixo, visto por um buraco nas nuvens: encostas verdes no escuro e o rio refletindo o céu
func make_valley() -> Image:
	var img: Image = L.blank(W, H)
	var v: Array = HR.valley
	for y in range(int(HOLE.y - HOLE_R.y) - 1, int(HOLE.y + HOLE_R.y) + 2):
		for x in range(int(HOLE.x - HOLE_R.x) - 1, int(HOLE.x + HOLE_R.x) + 2):
			if not in_hole(x, y, 1.12):
				continue
			var n := vn2(x * 0.2, y * 0.35, 17)
			var c: String = v[0] if n < 0.4 else (v[1] if n < 0.78 else v[2])
			# encosta mais clara do lado do sol
			if (x > HOLE.x) == (SUN.x > HOLE.x) and n > 0.55:
				c = v[2]
			P(img, x, y, c)
	# rio serpenteando
	for i in 80:
		var t := i / 79.0
		var x := lerpf(HOLE.x - 22.0, HOLE.x + 20.0, t) + 4.0 * sin(t * PI * 3.0)
		var y := lerpf(HOLE.y - 6.0, HOLE.y + 8.0, t)
		if in_hole(x, y, 1.0):
			P(img, int(x), int(y), SK[6])
			P(img, int(x) + 1, int(y), SK[5] if i % 7 else SK[7])
	# luzes da cidade lá embaixo (noite e madrugada): casinhas ao longo do rio
	if HR.city > 0:
		var lights := [[-20, -3], [-16, -2], [-12, -4], [-9, 0], [-4, 1], [-1, -1], [3, 2], [6, 0], [9, 3], [13, 4],
			[16, 2], [19, 5], [-14, 3], [1, 5], [11, -3], [-6, -5], [22, 1], [-24, 0]]
		var n := lights.size() if HR.city >= 2 else 7
		for i in n:
			var lx := int(HOLE.x) + int(lights[i][0])
			var ly := int(HOLE.y) + int(lights[i][1])
			if in_hole(lx, ly, 0.9):
				P(img, lx, ly, "y1" if i % 3 else "y2")
				if HR.city >= 2 and i % 4 == 0:
					P(img, lx + 1, ly, "y0")
	# névoa nas bordas do buraco
	for y in range(int(HOLE.y - HOLE_R.y) - 2, int(HOLE.y + HOLE_R.y) + 3):
		for x in range(int(HOLE.x - HOLE_R.x) - 2, int(HOLE.x + HOLE_R.x) + 3):
			if in_hole(x, y, 1.12) and not in_hole(x, y, 0.82) and (x + y) % 2 == 0:
				P(img, x, y, SK[4])
	return img

## fiapos de névoa que nascem, andam e somem (ciclo fecha no laço de NFR quadros, sem emenda)
func make_mist(q: int) -> Image:
	var img: Image = L.blank(W, H)
	var wisps := [[60, 170, 50, 6.0, 0.0], [300, 160, 64, 6.0, 0.7], [400, 166, 54, 6.0, 0.25], [330, 174, 50, 5.0, 0.45]]
	for wi in wisps.size():
		var w: Array = wisps[wi]
		var t := fposmod(float(q) / NFR + float(w[4]), 1.0)
		var life := sin(t * PI)
		var cx := float(w[0]) + t * 40.0
		var cy := float(w[1])
		var hl := float(w[2])
		var th := float(w[3])
		for y in range(int(cy - th) - 1, int(cy + th) + 2):
			for x in range(int(cx - hl), int(cx + hl) + 1):
				var u := (x - cx) / hl
				var v := (y - cy) / th
				var d := (1.0 - u * u) * (1.0 - v * v) * life
				d *= 0.45 + 0.55 * vn2(x * 0.08 + wi * 7.0, y * 0.3, 90 + wi)
				d = minf(d * HR.mist, 0.45 * minf(HR.mist, 1.5))
				if d > bayer(x, y) + 0.05:
					P(img, x, y, SK[5])
	return img

# ================================================================== cachoeira e pássaros
func make_fall(q: int) -> Image:
	## água: corpo claro e frio (reflete o céu), riscos brancos descendo, brilho de sol só na boca
	var img: Image = L.blank(W, H)
	var wc: Array = HR.water
	for x in range(FALL_X - 1, FALL_X + 5):
		P(img, x, FALL_Y0 - 1, wc[4] if (x + q) % 3 == 0 else wc[3])
	for y in range(FALL_Y0, FALL_Y1):
		var w := 3 + int((y - FALL_Y0) / 20.0)
		var x0 := FALL_X + 1 - (w - 3) / 2 + int(round(sin(y * 0.07 + 1.0) * 0.7))
		for i in w:
			var x := x0 + i
			var off := int(hsh(i, 0, 3) * 13)
			var dash := posmod(y - q * 2 + off, 12)
			var c: String = wc[2] if (i + y / 7) % 3 else wc[1]
			if dash < 4:
				c = wc[3]
			elif dash < 6:
				c = wc[1]
			if y < FALL_Y0 + 5 and dash < 6:
				c = wc[4]
			if i == 0 or i == w - 1:
				c = wc[0] if (y + q + i) % 2 == 0 else wc[1]
			P(img, x, y, c)
		if hsh(y, q % 6, 4) > 0.82:
			P(img, x0 - 1, y, wc[1])
		if hsh(y, q % 6, 5) > 0.82:
			P(img, x0 + w, y, wc[1])
	# nuvem de borrifo no pé da queda (pulsa) se misturando com a névoa
	var pr = 9.0 + [0.0, 0.6, 1.2, 1.8, 1.2, 0.6][q % 6]
	for y in range(FALL_Y1 - 10, FALL_Y1 + 4):
		for x in range(FALL_X - 14, FALL_X + 20):
			var nx = (x - FALL_X - 3.0) / (pr + 3.0)
			var ny := (y - FALL_Y1 + 3.0) / 6.0
			var rr = nx * nx + ny * ny
			if rr < 1.0 and (rr < 0.25 or (rr < 0.6 and (x + y) % 2 == 0) or (x + y + q) % 4 == 0):
				P(img, x, y, wc[3] if rr < 0.25 else wc[2])
	return img

const BIRD := [[[-2, -2], [-1, -1], [0, 0], [1, -1], [2, -2]], [[-2, -1], [-1, 0], [0, 0], [1, 0], [2, -1]],
	[[-2, 1], [-1, 0], [0, 0], [1, 0], [2, 1]]]

func make_birds(q: int) -> Image:
	var img: Image = L.blank(W, H)
	# bando: atravessa de trás do pilar esquerdo até trás do pilar direito (a volta do laço fica escondida)
	var fl := [[0, 0], [8, -3], [15, 1], [-7, 4], [22, -2], [-13, 0]]
	for i in fl.size():
		var t := float(posmod(q * 2 + i * 3, NFR * 2)) / float(NFR * 2)
		var x := int(lerpf(178.0, 470.0, t)) + int(fl[i][0])
		var y := int(108.0 + 7.0 * sin(t * TAU) + fl[i][1])
		var fr: int = [0, 1, 2, 1][posmod(q + i, 4)]
		for p in BIRD[fr]:
			P(img, x + int(p[0]), y + int(p[1]), SK[0])
	# gavião planando em volta do paredão
	var a := float(q) / NFR * TAU
	var gx := int(258.0 + 30.0 * cos(a))
	var gy := int(74.0 + 8.0 * sin(a))
	var glide := [[-4, -1], [-3, 0], [-2, 0], [-1, 1], [0, 1], [1, 1], [2, 0], [3, 0], [4, -1], [0, 2]]
	var flap := [[-4, 1], [-3, 1], [-2, 0], [-1, 0], [0, 1], [1, 0], [2, 0], [3, 1], [4, 1], [0, 2]]
	for p in (flap if q % 12 < 2 else glide):
		P(img, gx + int(p[0]), gy + int(p[1]), SK[0])
	return img

# ================================================================== terraço (estático)
func hw(y: float) -> float:
	return 250.0 * (y - VPY) / (FLOOR_Y - VPY)

func floor_u(x: float, y: float) -> float:
	return (x + 0.5 - VPX) / hw(y + 0.5)

const ROWS := [220, 225, 231, 238, 246, 255, 265, 276, 288, 301, 315, 330, 346, 362]
const DECK_U := 0.3
const DECK_Y := 230

func row_of(y: int) -> int:
	var ri := 0
	for i in ROWS.size():
		if ROWS[i] <= y:
			ri = i
	return ri

## Sombra projetada por SILHUETA: volta do ponto do chão até o plano do parapeito (linha y 221) na direção do sol e vê se ali,
## na altura certa, tem pedra (pilar, viga, ruína com o vão do arco, parapeito, postes, mastro). Assim cada hora tem a sua sombra.
var _casters := []
func _ruin_tops() -> void:
	_casters = []
	for x in 146:
		_casters.append(ruin_top(x))

func caster_solid(x: float, yy: float) -> bool:
	var xi := int(floor(x))
	var yi := int(floor(yy))
	if yi > 221 or xi < -40 or xi >= W + 40:
		return false
	var in_st := xi >= GAP_STAIRS.x and xi <= GAP_STAIRS.y
	if yi >= PAR_TOP and not in_st:
		return true
	if ((xi >= GAP_STAIRS.x - 8 and xi < GAP_STAIRS.x) or (xi > GAP_STAIRS.y and xi <= GAP_STAIRS.y + 9)) and yi >= 184:
		return true
	if (xi >= PIL_L.x - 3 and xi <= PIL_L.y + 3) or (xi >= PIL_R.x - 3 and xi <= PIL_R.y + 3):
		return yi >= 34
	if xi >= PIL_L.x - 8 and xi <= PIL_R.y + 8 and yi >= BEAM_Y and yi <= BEAM_Y + 7:
		return true
	if xi >= 0 and xi < 146:
		if _casters.is_empty():
			_ruin_tops()
		return yi >= float(_casters[xi]) and not arch_open(xi, yi)
	if xi < 0:
		return yi >= 40
	if xi >= POLE_X - 1 and xi <= POLE_X + 2 and yi >= 18:
		return true
	return false

func in_shadow(x: int, y: int) -> float:
	## 0 = sol, 1 = sombra; 0,5 = borda (vira dither)
	var shd: float = HR.shd
	if shd <= 0.0:
		return 0.0
	var k := float(y - 221) + 0.5
	if k <= 0.0:
		return 0.0
	var yy := 221.0 - k / shd
	var cov := 0.0
	for o in [-0.3, 0.3]:
		if caster_solid(x + 0.5 + o - HR.sdx * k, yy):
			cov += 0.5
	return cov

# ---- lajes: largura variada por fiada (em u), procurada por busca binária
var _cuts := {}
func row_cuts(ri: int) -> PackedFloat32Array:
	if _cuts.has(ri):
		return _cuts[ri]
	var a := PackedFloat32Array()
	var u := -2.6 - hsh(ri, 0, 20) * 0.2
	var k := 0
	while u < 2.8:
		a.append(u)
		var wide := hsh(ri, k, 22) > 0.7
		u += (0.24 + hsh(ri, k, 21) * 0.1) if wide else (0.13 + hsh(ri, k, 21) * 0.08)
		k += 1
	_cuts[ri] = a
	return a

func slab_of(u: float, ri: int) -> int:
	return row_cuts(ri).bsearch(u, false) - 1

## caminhos gastos: da escadaria (direita) e do arco (esquerda) até o tablado, em V (levam o olho para o saco)
func wear_at(u: float, y: int) -> float:
	var t := clampf((y - 221.0) / 62.0, 0.0, 1.0)
	var best := 0.0
	for side in [1.0, -1.0]:
		var u0 := 0.93 if side > 0.0 else 0.96
		var up: float = side * (DECK_U + 0.03 + (u0 - DECK_U - 0.03) * pow(1.0 - t, 1.5))
		var w := 0.07 + 0.05 * t
		if y > 300:
			continue
		best = maxf(best, clampf(1.0 - absf(u - up) / w, 0.0, 1.0))
	return best

func make_floor() -> Image:
	var img: Image = L.blank(W, H)
	for y in range(FLOOR_Y, H):
		var ri := row_of(y)
		var r0: int = ROWS[ri]
		var r1: int = ROWS[mini(ri + 1, ROWS.size() - 1)]
		for x in W:
			var u := floor_u(x, y)
			var c := ""
			var deck := absf(u) <= DECK_U and y >= DECK_Y
			var step := 0
			if deck:
				var pu := (u / DECK_U + 1.0) * 5.0
				var pl := int(floor(pu))
				var pl_prev := int(floor((floor_u(x - 1, y) / DECK_U + 1.0) * 5.0))
				c = "br3" if hsh(pl, 0, 44) > 0.55 else "br2"
				if vn(y * 0.3 + pl * 13.0, 45) > 0.88:
					c = color_name(L.shade(L.col(c), -1))
				if pl != pl_prev:
					c = "br1"
				var jy := [246, 265, 288, 315]
				for j in jy.size():
					if y == jy[j] and (pl + j) % 2 == 0:
						c = "br1"
				if (y == 240 or y == 276 or y == 301) and absf(pu - pl - 0.25) < 0.08:
					c = "br0"
				# lugar dos pés do lutador: madeira lustrada e marcas de sola
				var fd := Vector2((x - 303) / 30.0, (y - 271) / 8.0).length()
				if c != "br1" and c != "br0" and fd < 1.0:
					if (1.0 - fd) * 1.3 > bayer(x, y) and c == "br2":
						c = "br3"
					if hsh(x / 2, y, 46) > 0.985:
						c = "br1"
				if y == DECK_Y or absf(absf(u) - DECK_U) < 0.004:
					c = "br0"
			else:
				var sl := slab_of(u, ri)
				var sl_prev := slab_of(floor_u(x - 1, y), ri)
				var hv := hsh(sl, ri, 3)
				var wear := wear_at(u, y)
				var side := clampf((absf(u) - 0.42) / 0.55, 0.0, 1.0)
				if y < 228:
					side = maxf(side, 0.6 * (228 - y) / 7.0)   # musgo no pé do parapeito
				side *= 1.0 - wear
				c = "g1"
				if hv < 0.22:
					c = "g0"
				elif hv > 0.86:
					c = "g2"
				var joint: bool = sl != sl_prev or y == r0
				var hole := hv > 0.955 and absf(u) > 0.5 and absf(u) < 1.3 and ri >= 3 and ri <= 10
				if hole:
					# laje que sumiu: terra com capim
					c = "br1" if hsh(x, y, 34) > 0.35 else "br0"
					if vn2(x * 0.4, y * 0.7, 35) > 0.5 and (x + y) % 2 == 0:
						c = "gr1"
					if hsh(x, y, 36) > 0.93:
						c = "gr2"
					if joint:
						c = "d1"
				elif joint:
					c = "d2" if wear < 0.5 else "g0"
					if hsh(x, y, 5) < 0.06 + 0.8 * side:
						c = "gr1" if hsh(x, y, 6) < 0.55 else "gr0"
				else:
					var fx := floor_u(x, y) - row_cuts(ri)[sl]
					var fy := float(y - r0) / float(maxi(r1 - r0, 1))
					# borda de cima da laje gasta pega luz (chanfro)
					if y == r0 + 1:
						step += 1
					# mancha (água parada, liquen escuro) e pintinhas
					if wear < 0.3:
						if vn2(x * 0.09, y * 0.22, 7 + ri) > 0.78 and (x + y) % 2 == 0:
							step -= 1
						var sp := hsh(x, y, 4)
						if sp < 0.012:
							step -= 1
						elif sp > 0.978:
							step += 1
					# liquen verde nas lajes das bordas
					if side > 0.0 and vn2(x * 0.14, y * 0.3, 8) > 0.8 - side * 0.25 and (x + y) % 2 == 0:
						c = "gr1" if hsh(x, y, 9) > 0.3 else "gr0"
					# laje rachada
					if hv > 0.9 and absf(fx * 9.0 - 0.3 - fy * 0.5) < 0.05:
						c = "d2"
					# quina lascada
					if fy < 0.25 and fx < 0.012 and hsh(sl, ri, 37) > 0.8:
						c = "d2"
					# caminho gasto: pedra mais lisa e clara
					if wear > 0.45 or wear > bayer(x, y) * 0.45 + 0.05:
						step += 1
				var col_c0: Color = L.col(c)
				if step != 0:
					col_c0 = L.shade(col_c0, step)
				c = color_name(col_c0)
				step = 0
				# sombra de contato ao lado do tablado (o tablado é 2 dedos mais alto)
				if y >= DECK_Y and absf(u) > DECK_U and absf(u) < DECK_U + 0.016:
					step -= 1
			var col_c: Color = L.col(c)
			var sh := in_shadow(x, y)
			var shaded := sh > bayer(x, y)
			if shaded:
				step -= 1
			elif HR.lit:
				var lit_k := 1.0 if HOUR == "noon" else clampf((318.0 - y) / 60.0, 0.0, 1.0)
				if not deck and lit_k > bayer(x + 1, y):
					step += 1
					# poça de sol entre os pilares
					var k2 := float(y - 221)
					var xp: float = x - HR.sdx * k2
					if HOUR != "noon" and y < 252 and xp > PIL_L.y and xp < PIL_R.x and (252 - y) / 22.0 > bayer(x, y + 2):
						step += 1
			if shaded and y > 300 and not deck:
				step -= 1
			if y == 221:
				step -= 1
			if y > 304 and absf(floor_u(x, y)) > 0.9:
				step -= 1
			if step != 0:
				col_c = L.shade(col_c, clampi(step, -2, 2))
			img.set_pixel(x, y, col_c)
	# capim nascendo nas juntas (tufinhos para cima) e florzinhas, mais nos cantos
	for i in 420:
		var x := int(hsh(i, 1, 24) * W)
		var ri := 1 + int(hsh(i, 2, 24) * 10)
		var y: int = ROWS[ri]
		var u := floor_u(x, y)
		var side := clampf((absf(u) - 0.45) / 0.55, 0.0, 1.0)
		if (absf(u) <= DECK_U + 0.03 and y >= DECK_Y) or hsh(i, 3, 24) > side * 0.9 or wear_at(u, y) > 0.0:
			continue
		var hh := 1 + int(hsh(i, 4, 24) * (2.0 + side * 2.0))
		for k in hh:
			P(img, x, y - k, "gr1" if k < hh - 1 else "gr2")
		if hsh(i, 5, 24) > 0.5:
			P(img, x + 1, y - 1, "gr1")
			P(img, x - 1, y, "gr0")
		if hsh(i, 6, 24) > 0.9:
			P(img, x, y - hh, ["y1", "white", "r3", "b3"][i % 4])
	mat(img)
	# pedrinhas soltas na frente do remendo do parapeito
	for i in 14:
		var x := GAP_REPAIR.x + int(hsh(i, 1, 9) * 34)
		var y := 222 + int(hsh(i, 2, 9) * 6)
		P(img, x, y, "g2")
		P(img, x, y + 1, "d2")
	return img

## esteira de palha trançada com debrum azul da escola, presa por 2 pedras; toalha dobrada e chinelos
const MAT_U := Vector2(-0.70, -0.42)
const MAT_Y := Vector2i(286, 326)
func mat(img: Image) -> void:
	for y in range(MAT_Y.x, MAT_Y.y + 1):
		var v := float(y - MAT_Y.x) / float(MAT_Y.y - MAT_Y.x)
		for x in W:
			var u := floor_u(x, y)
			if u < MAT_U.x or u > MAT_U.y:
				continue
			var fu := (u - MAT_U.x) / (MAT_U.y - MAT_U.x)
			var c := ""
			var border := fu < 0.06 or fu > 0.94 or y < MAT_Y.x + 2 or y > MAT_Y.y - 2
			if border:
				c = "b1"
				if y == MAT_Y.x or (fu > 0.94 and fu < 0.955):
					c = "b2"
				if y == MAT_Y.y or fu < 0.015:
					c = "b0"
				# pesponto
				if (y == MAT_Y.x + 1 or y == MAT_Y.y - 1) and x % 3 == 0 and fu > 0.06 and fu < 0.94:
					c = "cream"
			else:
				# trança cesto: blocos 2x2 alternando fio deitado e fio em pé
				var cu := int(floor(fu * 26.0))
				var cv := int(floor(v * 13.0))
				var horiz := ((cu / 2) + (cv / 2)) % 2 == 0
				if horiz:
					c = "y0" if y % 2 == 0 else "br3"
				else:
					c = "y0" if cu % 2 == 0 else "br3"
				if (cu % 2 == 0 and not horiz and floor_u(x - 1, y) < MAT_U.x + (cu * (MAT_U.y - MAT_U.x) / 26.0)) or hsh(x, y, 48) > 0.96:
					c = "br2"
				# palha mais escura e puída no meio (onde se cai)
				if Vector2((fu - 0.5) * 2.0, (v - 0.55) * 2.0).length() < 0.55 and hsh(x, y, 49) > 0.6:
					c = "br2" if c == "br3" else "br3"
			var col_c = L.col(c)
			if in_shadow(x, y) > bayer(x, y):
				col_c = L.shade(col_c, -1)
			img.set_pixel(x, y, col_c)
	# duas pedras segurando os cantos de trás
	for pu in [MAT_U.x + 0.02, MAT_U.y - 0.03]:
		var px := int(VPX + pu * hw(MAT_Y.x + 1))
		var st: Image = L.blank(7, 5)
		L.ellipse(st, 3.0, 2.5, 3.2, 2.2, "g1")
		L.R(st, 1, 1, 4, 1, "g2")
		P(st, 2, 1, "g3")
		L.stamp(img, st, px - 3, MAT_Y.x - 3)
	# toalha dobrada (listra vermelha) no canto de trás à direita
	var tx := int(VPX + (MAT_U.y - 0.07) * hw(MAT_Y.x + 6))
	var tw: Image = L.blank(13, 6)
	L.R(tw, 0, 0, 13, 6, "cream")
	L.R(tw, 0, 0, 13, 1, "white")
	L.R(tw, 0, 4, 13, 2, "g3")
	L.R(tw, 0, 2, 13, 1, "r2")
	P(tw, 12, 1, "g3")
	L.stamp(img, tw, tx - 6, MAT_Y.x + 5)
	# chinelos na pedra, ao lado da frente da esteira
	var cx := int(VPX + (MAT_U.y + 0.05) * hw(MAT_Y.y - 4))
	for k in 2:
		var ch: Image = L.blank(4, 8)
		L.ellipse(ch, 1.5, 3.8, 1.9, 3.9, "b2")
		L.R(ch, 0, 2, 4, 1, "white")
		P(ch, 1, 1, "white")
		P(ch, 2, 1, "white")
		L.stamp(img, ch, cx + k * 6, MAT_Y.y - 10 + k)


var _names := {}
func color_name(c: Color) -> String:
	var hx := c.to_html(false)
	if _names.is_empty():
		for k in L.C:
			var h2: String = (L.C[k] as Color).to_html(false)
			if not _names.has(h2) or k.length() < 3:
				_names[h2] = k
	return _names.get(hx, "ink")

func stone(x: int, y: int, base: String, seed: int) -> String:
	var n := hsh(x, y, seed)
	if n < 0.07:
		return color_name(L.shade(L.col(base), -1))
	if n > 0.95:
		return color_name(L.shade(L.col(base), 1))
	return base

func make_parapet() -> Image:
	var img: Image = L.blank(W, H)
	var rim: String = HR.rim
	var courses := [[202, 210], [210, 220]]
	for x in W:
		var in_rep := x >= GAP_REPAIR.x and x <= GAP_REPAIR.y
		var in_st := x >= GAP_STAIRS.x and x <= GAP_STAIRS.y
		if in_st:
			continue
		# capa (laje de cima)
		if not in_rep:
			for y in range(PAR_TOP, 202):
				var c := "g2" if y <= 197 else ("g1" if y < 201 else "d2")
				if y == PAR_TOP:
					c = rim if hsh(x, 0, 12) > 0.25 else "g3"
				if x % 37 == 0 and y > 197:
					c = "d1"
				P(img, x, y, stone(x, y, c, 13))
		# fiadas de blocos
		for ci in courses.size():
			var y0: int = courses[ci][0]
			var y1: int = courses[ci][1]
			if in_rep and ci == 0:
				continue
			for y in range(y0, y1):
				var bw := 22
				var off := (ci * 11 + int(hsh(ci, 0, 1) * 7))
				var bx := int(floor(float(x + off) / bw))
				var fx := posmod(x + off, bw)
				var tone := "g1" if hsh(bx, ci, 14) > 0.25 else "g0"
				var c := tone
				if fx == 0 or y == y0:
					c = "d1"
				elif y == y0 + 1:
					c = color_name(L.shade(L.col(tone), 1))
				elif y == y1 - 1:
					c = "d2"
				# musgo escorrendo da capa
				if y < y0 + 4 and vn2(x * 0.2, y * 0.5, 15) > 0.7 and (x + y) % 2 == 0:
					c = "gr1"
				P(img, x, y, stone(x, y, c, 16))
		P(img, x, 220, "ink")
	# tufos de capim e florzinhas em cima da capa
	for x in range(0, W, 3):
		if (x >= GAP_REPAIR.x and x <= GAP_REPAIR.y) or (x >= GAP_STAIRS.x and x <= GAP_STAIRS.y):
			continue
		var n := hsh(x, 3, 17)
		if n > 0.62:
			var hh := 1 + int(n * 3)
			for k in hh:
				P(img, x, PAR_TOP - 1 - k, "gr1" if k < hh - 1 else "gr2")
			P(img, x + 1, PAR_TOP - 1, "gr1")
			if n > 0.93:
				P(img, x, PAR_TOP - hh - 1, "y1")
	# remendo com madeira nova
	var r0 := GAP_REPAIR.x
	var r1 := GAP_REPAIR.y
	for x in range(r0 - 2, r1 + 3):
		for y in [198, 199, 206, 207]:
			P(img, x, y, "y0" if y == 198 or y == 206 else "br3")
		P(img, x, 200, "br1")
		P(img, x, 208, "br1")
	for px in [r0, r0 + 15, r1]:
		L.R(img, px - 1, 196, 3, 24, "br2")
		L.R(img, px - 1, 196, 1, 24, "br3")
		P(img, px - 1, 195, "y0")
		P(img, px, 195, "y0")
		P(img, px + 1, 195, "br2")
		for y in [199, 207]:   # amarração de corda
			P(img, px - 1, y, "cream")
			P(img, px + 1, y + 1, "cream")
	# moringa e caneca em cima da capa
	var mx := 374
	var my := PAR_TOP
	var jug: Image = L.blank(9, 12)
	L.ellipse(jug, 4.5, 7.5, 4.2, 4.0, "br2")
	L.R(jug, 3, 1, 3, 3, "br2")
	L.R(jug, 2, 0, 5, 1, "br3")
	for y in 12:
		for x in 9:
			if jug.get_pixel(x, y).a > 0.0 and x <= 2 and y > 3:
				jug.set_pixel(x, y, L.col("br1"))
	P(jug, 6, 6, "br3")
	P(jug, 6, 7, "y0")
	L.stamp(img, jug, mx - 4, my - 12)
	var cup: Image = L.blank(3, 4)
	L.R(cup, 0, 0, 3, 4, "st2")
	L.R(cup, 0, 0, 1, 4, "st1")
	L.stamp(img, cup, mx + 7, my - 4)
	# postes de pedra da saída da escadaria + corrimão de corda nova descendo
	for px in [GAP_STAIRS.x - 8, GAP_STAIRS.y + 1]:
		L.R(img, px, 186, 8, 34, "g1")
		L.R(img, px, 186, 8, 1, rim)
		L.R(img, px - 1, 184, 10, 3, "g2")
		L.R(img, px - 1, 183, 10, 1, rim)
		L.R(img, px + 7, 187, 1, 33, "g0")
		for y in range(186, 220, 7):
			L.R(img, px, y, 8, 1, "d2")
		P(img, px + 3, 196, "gr1")
		P(img, px + 4, 197, "gr1")
	var a := Vector2(GAP_STAIRS.x - 4, 190)
	var b := Vector2(GAP_STAIRS.y + 5, 190)
	for i in 41:
		var t := i / 40.0
		var p := a.lerp(b, t)
		p.y += sin(t * PI) * 9.0
		P(img, int(p.x), int(p.y), "cream" if i % 3 else "br3")
	# primeiros degraus da escadaria (a borda do terraço e dois degraus que somem)
	for st in 3:
		var y := 214 + st * 3
		L.R(img, GAP_STAIRS.x, y, GAP_STAIRS.y - GAP_STAIRS.x + 1, 1, "g2" if st == 0 else "g1")
		L.R(img, GAP_STAIRS.x, y + 1, GAP_STAIRS.y - GAP_STAIRS.x + 1, 2, "d2")
	# degrau de cima afundado no meio, de tanto subir e descer (decoração, sem hover)
	var mid := (GAP_STAIRS.x + GAP_STAIRS.y) / 2.0
	for x in range(GAP_STAIRS.x + 6, GAP_STAIRS.y - 5):
		var dip := 1.0 - absf(x - mid) / 11.0
		if dip > 0.35:
			P(img, x, 214, "g1")
			P(img, x, 215, "g2" if dip > 0.7 else "g1")
		elif dip > 0.0:
			P(img, x, 214, "g2" if x % 2 else "g1")
	for x in range(GAP_STAIRS.x, GAP_STAIRS.y + 1):
		P(img, x, 220, "ink")
	return img

func arch_open(x: float, y: float) -> bool:
	if x < ARCH_C.x - ARCH_RI or x > ARCH_C.x + ARCH_RI or y > 221.0:
		return false
	if y >= ARCH_C.y:
		return true
	return Vector2(x - ARCH_C.x, y - ARCH_C.y).length() < ARCH_RI

func ruin_top(x: int) -> float:
	var t := 38.0
	if x < 34:
		t = 38.0
	elif x < 62:
		t = 46.0
	elif x < 92:
		t = 58.0 + (x - 62) * 0.5
	elif x < 120:
		t = 76.0
	else:
		t = 64.0
	return t + 4.0 * (vn(x * 0.4, 33) - 0.5) + (3.0 if hsh(x / 4, 0, 34) > 0.8 else 0.0)

func make_ruin() -> Image:
	var img: Image = L.blank(W, H)
	var rim: String = HR.rim
	var sun_right := SUN.x > 160
	for x in range(0, 146):
		var top := int(ruin_top(x))
		for y in range(top, 222):
			if arch_open(x, y):
				continue
			var d := Vector2(x + 0.5 - ARCH_C.x, y + 0.5 - ARCH_C.y).length()
			var c := ""
			if y < ARCH_C.y + 1 and d >= ARCH_RI and d < ARCH_RO:
				# aduelas do arco (pedra lavrada mais clara, juntas radiais)
				var ang := atan2(y + 0.5 - ARCH_C.y, x + 0.5 - ARCH_C.x)
				var seg := int(floor((ang + PI) / (PI / 11.0)))
				var seg_prev := int(floor((atan2(y + 0.5 - ARCH_C.y, x - 0.5 - ARCH_C.x) + PI) / (PI / 11.0)))
				c = "g2" if seg % 2 == 0 else "g1"
				if seg == 10 or seg == 11:
					c = "g2"   # pedra-chave
				if seg != seg_prev or d >= ARCH_RO - 1.0:
					c = "d1"
				if d < ARCH_RI + 1.0:
					c = "g3" if (sun_right == (x < ARCH_C.x)) else "d2"
			else:
				# pedra antiga: fiadas de altura variada, blocos de largura variada, quinas gastas
				var cr := 0
				var ytop := 221
				var ch := 10
				while true:
					ch = 9 + int(hsh(cr, 0, 31) * 6)
					if y > ytop - ch:
						break
					ytop -= ch
					cr += 1
				var fy := ytop - y
				var bx := 0
				var acc := -int(hsh(cr, 1, 35) * 30)
				var bw := 20
				while true:
					bw = 14 + int(hsh(cr, bx, 32) * 22)
					if x < acc + bw:
						break
					acc += bw
					bx += 1
				var fx := x - acc
				var hv := hsh(bx, cr, 36)
				c = "g0" if hv < 0.45 else ("g1" if hv < 0.88 else "d2")
				var corner := (fx <= 1 or fx >= bw - 2) and (fy <= 1 or fy >= ch - 2)
				if fx == 0 or fy == 0 or corner:
					c = "d1"
				elif fy == 1 or fx == bw - 1:
					c = color_name(L.shade(L.col(c), -1))
				elif fy == ch - 1 or fx == 1:
					c = color_name(L.shade(L.col(c), 1))
				# musgo na parte de baixo e manchas de umidade
				if y > 170 and vn2(x * 0.1, y * 0.15, 37) > 0.62 and (x + y) % 2 == 0:
					c = "gr0" if y > 200 else "gr1"
				if hsh(x, y, 38) < 0.05:
					c = color_name(L.shade(L.col(c), -1))
			# luz que entra pelas quinas do vão (face interna dos pés do arco)
			if y >= ARCH_C.y and (x == int(ARCH_C.x - ARCH_RI) - 1 or x == int(ARCH_C.x - ARCH_RI) - 2) and sun_right:
				c = rim if x == int(ARCH_C.x - ARCH_RI) - 1 else "g2"
			if y >= ARCH_C.y and (x == int(ARCH_C.x + ARCH_RI) + 1 or x == int(ARCH_C.x + ARCH_RI) + 2) and not sun_right:
				c = rim if x == int(ARCH_C.x + ARCH_RI) + 1 else "g2"
			P(img, x, y, stone(x, y, c, 39))
		# topo quebrado com borda acesa e capim
		P(img, x, top, rim if hsh(x, 1, 40) > 0.3 else "g2")
		P(img, x, top - 1, "ink")
		if hsh(x, 2, 40) > 0.6:
			var hh := 1 + int(hsh(x, 3, 40) * 4)
			for k in hh:
				P(img, x, top - 1 - k, "gr1" if k < hh - 1 else "gr2")
	# contorno do lado direito da ruína (encosta no pilar)
	for y in range(int(ruin_top(145)), 222):
		P(img, 145, y, "ink")
	# nicho com a mala dos três países (pé esquerdo)
	var nx0 := 7
	var nx1 := 34
	for y in range(148, 181):
		for x in range(nx0, nx1 + 1):
			var inside := false
			if y >= 162:
				inside = true
			else:
				inside = Vector2(x + 0.5 - 20.5, y + 0.5 - 162.0).length() < 13.6
			if inside:
				P(img, x, y, "d1" if y > 176 or (x + y) % 5 else "d2")
	for x in range(nx0 - 1, nx1 + 2):
		P(img, x, 179, "g2")
		P(img, x, 180, rim if HOUR == "morning" else "g3")
		P(img, x, 181, "d1")
	# escada de mão nova encostada no pé direito
	for i in 96:
		var t := i / 95.0
		var y := int(lerpf(221.0, 126.0, t))
		var x0 := int(lerpf(122.0, 131.0, t))
		P(img, x0, y, "br3")
		P(img, x0 + 1, y, "br2")
		P(img, x0 + 10, y, "br3")
		P(img, x0 + 11, y, "br2")
		if y % 9 == 0:
			L.R(img, x0 + 2, y, 8, 1, "y0")
			L.R(img, x0 + 2, y + 1, 8, 1, "br1")
	# balde de massa (reforma)
	var bk: Image = L.blank(10, 9)
	L.R(bk, 1, 1, 8, 8, "st1")
	L.R(bk, 1, 1, 3, 8, "st0")
	L.R(bk, 6, 2, 2, 6, "st2")
	L.R(bk, 1, 0, 8, 2, "g3")
	L.R(bk, 3, 0, 3, 1, "cream")
	P(bk, 7, 0, "br2")
	L.stamp(img, bk, 100, 212)
	# árvore torta nascendo no alto da ruína
	tree(img)
	# hera descendo pela ruína e pelo arco
	for i in 9:
		var vx := int(hsh(i, 1, 41) * 140)
		var vy0 := int(ruin_top(vx)) + 1
		var ln := 12 + int(hsh(i, 2, 41) * 34)
		for k in ln:
			var xx := vx + int(round(sin(k * 0.35 + i) * 1.2))
			var yy := vy0 + k
			if arch_open(xx, yy):
				break
			P(img, xx, yy, "gr0")
			if k % 3 == 0:
				P(img, xx + (1 if k % 2 else -1), yy, "gr2" if hsh(i, k, 42) > 0.5 else "gr1")
	return img

func mala() -> Image:
	var m: Image = L.blank(25, 15)
	L.R(m, 0, 2, 25, 13, "ink")
	L.R(m, 1, 3, 23, 11, "br1")
	L.R(m, 1, 3, 23, 2, "br2")
	L.R(m, 1, 12, 23, 2, "br0")
	L.R(m, 1, 6, 23, 1, "br0")   # tampa
	L.R(m, 9, 0, 7, 1, "ink")    # alça
	P(m, 9, 1, "ink")
	P(m, 15, 1, "ink")
	L.R(m, 10, 1, 5, 1, "br0")
	for c in [Vector2i(1, 3), Vector2i(22, 3), Vector2i(1, 12), Vector2i(22, 12)]:
		L.R(m, c.x, c.y, 2, 2, "st2")
	P(m, 12, 6, "st3")
	P(m, 12, 7, "st2")
	# 3 adesivos de países inventados, desbotados (bandeiras da liga mundial)
	var st := [[2, ["r2", "cream"]], [9, ["b2", "y1"]], [16, ["gr2", "cream"]]]
	for i in st.size():
		var x0: int = st[i][0]
		var cs: Array = st[i][1]
		L.R(m, x0, 8, 7, 5, "cream")
		for yy in 3:
			for xx in 5:
				var c: String = cs[0]
				if i == 0 and xx + (2 - yy) > 4:
					c = cs[1]
				if i == 1 and xx == 2 and yy == 1:
					c = cs[1]
				if i == 2 and yy == 1 and xx % 2 == 0:
					c = cs[1]
				P(m, x0 + 1 + xx, 9 + yy, c)
	P(m, 8, 8, "br1")   # canto descolando do 1º
	P(m, 7, 8, "cream")
	return m

func tree(img: Image) -> void:
	var rim: String = HR.rim if HR.rim != "white" else "gr3"
	var leaves: Image = L.blank(70, 40)
	var clumps := [[12, 14, 10, 5], [32, 10, 11, 6], [50, 16, 8, 4], [24, 22, 7, 4], [42, 24, 6, 3]]
	for cl in clumps:
		L.ellipse(leaves, cl[0], cl[1], cl[2], cl[3], "gr0")
	for cl in clumps:
		for y in range(int(cl[1] - cl[3]), int(cl[1])):
			for x in range(int(cl[0] - cl[2]), int(cl[0] + cl[2])):
				if leaves.get_pixel(x, y).a > 0.0 and hsh(x, y, 43) > 0.45:
					P(leaves, x, y, "gr1")
	# borda acesa do lado do sol
	var out := leaves.duplicate()
	for y in 40:
		for x in 70:
			if leaves.get_pixel(x, y).a > 0.0:
				var nb := x + 1 if SUN.x > 160 else x - 1
				if (nb < 0 or nb >= 70 or leaves.get_pixel(nb, y).a == 0.0 or (y > 0 and leaves.get_pixel(x, y - 1).a == 0.0)) and hsh(x, y, 44) > 0.3:
					P(out, x, y, rim)
	# tronco
	var tr: Image = L.blank(70, 40)
	for i in 30:
		var t := i / 29.0
		var x := int(lerpf(20.0, 30.0, t) + sin(t * 3.0) * 4.0)
		var y := int(lerpf(39.0, 14.0, t))
		L.R(tr, x, y, 2, 1, "br0")
		P(tr, x + 1, y, "br1")
	for i in 12:
		var t := i / 11.0
		P(tr, int(lerpf(26, 12, t)), int(lerpf(24, 15, t)), "br0")
	blend(tr, out, 0, 0)
	L.stamp(img, tr, -6, 4)

func make_pillar(img: Image, px: Vector2i, painted: bool) -> void:
	var rim: String = HR.rim
	var x0 := px.x
	var x1 := px.y
	var sun_right := SUN.x > (x0 + x1) / 2.0
	var blocks := [47, 63, 78, 95, 111, 128, 144, 161, 177, 192, 206]
	for y in range(47, 206):
		var bi := 0
		for i in blocks.size():
			if blocks[i] <= y:
				bi = i
		var jag := int(round(1.2 * (vn(y * 0.3, x0) - 0.5)))
		var hv := hsh(bi, x0, 50)
		var base := "g1" if hv > 0.3 else "g0"
		for x in range(x0 + jag, x1 + 1 + jag):
			var c := base
			if y == blocks[bi]:
				c = "d1"
			elif y == blocks[bi] + 1:
				c = "g2"
			elif x == x0 + jag:
				c = "d1" if sun_right else rim
			elif x == x1 + jag:
				c = rim if sun_right else "d1"
			elif (x == x1 + jag - 1 and sun_right) or (x == x0 + jag + 1 and not sun_right):
				c = "g2"
			elif (x - x0) < 5 and sun_right or (x1 - x) < 5 and not sun_right:
				c = "g0" if base == "g1" else "d2"
			if hsh(x, y, 51) < 0.06:
				c = color_name(L.shade(L.col(c), -1))
			# musgo nas juntas
			if y >= blocks[bi] and y < blocks[bi] + 3 and vn2(x * 0.3, y * 0.5, 52 + x0) > 0.66:
				c = "gr1" if y == blocks[bi] + 1 else "gr0"
			P(img, x, y, c)
		P(img, x0 + jag - 1, y, "ink")
		P(img, x1 + jag + 1, y, "ink")
	# capitel e base (lajes mais largas)
	for spec in [[34, 47, 3], [206, 222, 3]]:
		for y in range(spec[0], spec[1]):
			for x in range(x0 - spec[2], x1 + spec[2] + 1):
				var c := "g1"
				if y == spec[0]:
					c = rim
				elif y == spec[0] + 1:
					c = "g2"
				elif y == spec[1] - 1:
					c = "d1"
				elif x == x0 - spec[2] or x == x1 + spec[2]:
					c = "ink"
				elif (sun_right and x - x0 < 3) or (not sun_right and x1 - x < 3):
					c = "g0"
				P(img, x, y, stone(x, y, c, 53))
		L.R(img, x0 - spec[2] - 1, spec[0], 1, spec[1] - spec[0], "ink")
		L.R(img, x1 + spec[2] + 1, spec[0], 1, spec[1] - spec[0], "ink")
	# relevo antigo no capitel: fileira de montanhas (^^^) gasta pelo tempo
	for x in range(x0 - 1, x1 + 2):
		var k := posmod(x - x0, 6)
		var yy := 41 - (k if k <= 3 else 6 - k)
		if hsh(x, 0, 58) > 0.18:
			P(img, x, yy, "d2")
			P(img, x, yy + 1, "g2")
	# capim no capitel
	for x in range(x0 - 3, x1 + 4):
		if hsh(x, 9, 54) > 0.55:
			P(img, x, 33, "gr1")
			if hsh(x, 10, 54) > 0.6:
				P(img, x, 32, "gr2")
	if not painted:
		# esquerdo: bloco rachado com cintas de ferro novas (reforma)
		for i in 14:
			P(img, x0 + 8 + i, 115 + int(i * 0.6) + (1 if i % 3 == 0 else 0), "ink")
		for yy in [113, 124]:
			L.R(img, x0 - 1, yy, x1 - x0 + 3, 2, "st1")
			L.R(img, x0 - 1, yy, x1 - x0 + 3, 1, "st2")
			for k in range(x0 + 3, x1, 9):
				P(img, k, yy, "st3")
		# hera descendo do capitel
		for i in 5:
			var vx := x0 + 3 + i * 7
			for k in 10 + int(hsh(i, 0, 55) * 30):
				var xx := vx + int(round(sin(k * 0.4 + i)))
				P(img, xx, 47 + k, "gr0")
				if k % 3 == 1:
					P(img, xx + 1, 47 + k, "gr1" if hsh(i, k, 56) > 0.5 else "gr2")
	else:
		# direito: o R da escola pintado na pedra antiga (tinta já com falhas)
		var sym := load_png(R + "assets/sprites/ui/school_symbol_16.png")
		var cxs := (x0 + x1) / 2 - 8
		for y in 16:
			for x in 16:
				var c := sym.get_pixel(x, y)
				if c.a > 0.0 and hsh(x, y, 57) > 0.12:
					var cc: Color = L.col("b2") if c.v < 0.5 else L.col("b3")
					img.set_pixel(cxs + x, 86 + y, cc)

func make_beam(img: Image) -> void:
	var x0 := PIL_L.x - 8
	var x1 := PIL_R.y + 8
	for x in range(x0, x1 + 1):
		for y in range(BEAM_Y, BEAM_Y + 8):
			var c := "br3"
			if y == BEAM_Y:
				c = "y0"
			elif y >= BEAM_Y + 6:
				c = "br1" if y == BEAM_Y + 7 else "br2"
			elif vn(x * 0.08 + y * 3.1, 60) > 0.74:
				c = "br2"
			if x == x0 or x == x1:
				c = "br2" if y > BEAM_Y and y < BEAM_Y + 7 else "br1"
			P(img, x, y, c)
		P(img, x, BEAM_Y - 1, "ink")
		P(img, x, BEAM_Y + 8, "ink")
	L.R(img, x0 - 1, BEAM_Y, 1, 8, "ink")
	L.R(img, x1 + 1, BEAM_Y, 1, 8, "ink")
	# amarrações de corda sobre os pilares
	for cx in [(PIL_L.x + PIL_L.y) / 2, (PIL_R.x + PIL_R.y) / 2]:
		for x in range(cx - 4, cx + 5):
			for y in range(BEAM_Y - 1, BEAM_Y + 9):
				if posmod(x + y, 3) != 0:
					P(img, x, y, "cream" if posmod(x + y, 3) == 1 else "g3")
		for y in range(BEAM_Y + 9, 34):
			P(img, cx - 4, y, "cream")
			P(img, cx + 4, y, "cream")
	# ganchos de ferro
	for hx in [258, 336]:
		P(img, hx - 1, BEAM_Y + 8, "st2")
		P(img, hx, BEAM_Y + 8, "st2")
		P(img, hx - 1, BEAM_Y + 9, "st1")
		P(img, hx, BEAM_Y + 9, "st1")

func make_pole(img: Image) -> void:
	# poste da bandeira (madeira nova) sobre um bloco de pedra antigo
	for y in range(22, 241):
		P(img, POLE_X - 1, y, "ink")
		P(img, POLE_X, y, "br2")
		P(img, POLE_X + 1, y, "br3" if SUN.x > POLE_X else "br1")
		P(img, POLE_X + 2, y, "ink")
	L.R(img, POLE_X - 1, 18, 4, 4, "y0")
	P(img, POLE_X - 1, 18, "y1")
	var sb: Image = L.blank(18, 12)
	L.R(sb, 0, 0, 18, 12, "g1")
	L.R(sb, 0, 0, 18, 2, "g2")
	L.R(sb, 0, 0, 18, 1, HR.rim)
	L.R(sb, 0, 10, 18, 2, "d2")
	L.R(sb, 0, 6, 18, 1, "d1")
	for x in 18:
		if hsh(x, 0, 61) > 0.5:
			P(sb, x, 2, "gr1")
	L.stamp(img, sb, POLE_X - 8, 240)

func make_terrace() -> Image:
	var img: Image = make_floor()
	blend(img, make_parapet(), 0, 0)
	blend(img, make_ruin(), 0, 0)
	make_pillar(img, PIL_L, false)
	make_pillar(img, PIL_R, true)
	make_beam(img)
	make_pole(img)
	# cordões dos lampiões (o lampião é sprite à parte)
	for lx in LAMPS:
		for y in range(BEAM_Y + 9, 40):
			P(img, lx, y, "d1")
	return img

# ================================================================== peças animadas da frente
func sag_pt(a: Vector2, b: Vector2, sag: float, t: float) -> Vector2:
	var p := a.lerp(b, t)
	p.y += sin(t * PI) * sag
	return p

## bandeirolas (laço de 12 quadros)
func make_bunting(q: int) -> Image:
	var img: Image = L.blank(W, H)
	var strings := [[Vector2(18, 46), Vector2(146, 36), 13.0], [Vector2(186, 36), Vector2(296, 36), 16.0],
		[Vector2(372, 36), Vector2(454, 36), 13.0], [Vector2(497, 38), Vector2(POLE_X, 30), 16.0]]
	var cols := ["b2", "cream", "r2", "y1", "gr2"]
	var ph := float(q) / NFR * TAU * 4.0
	var gi := 0
	for si in strings.size():
		var a: Vector2 = strings[si][0]
		var b: Vector2 = strings[si][1]
		var sag: float = strings[si][2] + sin(ph + si) * 1.0
		var n := int(a.distance_to(b))
		for i in n + 1:
			var p := sag_pt(a, b, sag, float(i) / n)
			P(img, int(p.x), int(p.y), "d1")
		var cnt := int(n / 8)
		for k in range(1, cnt):
			var t := float(k) / cnt
			var p := sag_pt(a, b, sag, t)
			var c: String = cols[gi % cols.size()]
			gi += 1
			var lean := int(round(sin(ph + k * 0.9 + si) * 1.2)) - 1
			for r in 6:
				var hwid := 2.5 * (1.0 - r / 6.0)
				var cxp := p.x + lean * (r / 5.0)
				for xx in range(int(round(cxp - hwid)), int(round(cxp + hwid))):
					var cc := c
					if r >= 4 or xx == int(round(cxp - hwid)):
						cc = color_name(L.shade(L.col(c), -1))
					P(img, xx, int(p.y) + 1 + r, cc)
	return img

## bandeira da escola no mastro (laço de 8 quadros)
func make_banner(q: int) -> Image:
	var img: Image = L.blank(W, H)
	var ph := float(q) / NFR * TAU * 4.0
	var fw := 44
	var fh := 20
	var fl: Image = L.blank(fw, fh)
	L.R(fl, 0, 0, fw, fh, "b1")
	L.R(fl, 0, 0, fw, 2, "cream")
	L.R(fl, 0, fh - 2, fw, 2, "cream")
	var sym := load_png(R + "assets/sprites/ui/school_symbol_16.png")
	for y in 16:
		for x in 16:
			if sym.get_pixel(x, y).a > 0.0:
				P(fl, fw - 22 + x, 2 + y, "cream" if sym.get_pixel(x, y).v > 0.45 else "g3")
	for y in fh:
		var notch := int(7.0 * (1.0 - absf(y - fh / 2.0 + 0.5) / (fh / 2.0)))
		for x in notch:
			fl.set_pixel(x, y, Color(0, 0, 0, 0))
	var ox := POLE_X - fw
	var oy := 22
	var fimg: Image = L.blank(fw + 2, fh + 10)
	for x in fw:
		var dist := float(fw - x)
		var amp := 2.2 * dist / fw
		var dy := int(round(amp * sin(dist / 8.0 - ph * 1.5)))
		var dsl := cos(dist / 8.0 - ph * 1.5)
		for y in fh:
			var c := fl.get_pixel(x, y)
			if c.a == 0.0:
				continue
			if dsl > 0.55:
				c = L.shade(c, -1)
			elif dsl < -0.75:
				c = L.shade(c, 1)
			fimg.set_pixel(x + 1, y + 5 + dy, c)
	blend(img, L.outlined(fimg), ox - 2, oy - 6)
	return img

## lampião (7x12): 0 apagado, 1 aceso, 2 aceso tremendo. Não troca com a hora (a luz é dele).
func lamp_sprite(fr: int) -> Image:
	var lp: Image = L.blank(7, 12)
	L.R(lp, 1, 0, 5, 2, "st0")
	P(lp, 3, 0, "st1")
	L.R(lp, 0, 2, 7, 7, "st0")
	L.R(lp, 1, 3, 5, 5, ("y1" if fr > 0 else "st2"))
	if fr == 1:
		L.R(lp, 2, 4, 3, 3, "y2")
	elif fr == 2:
		L.R(lp, 2, 5, 3, 2, "y2")
		P(lp, 3, 4, "y2")
	else:
		P(lp, 2, 4, "white")
	L.R(lp, 3, 2, 1, 7, "st0")
	L.R(lp, 1, 9, 5, 2, "y0")
	L.R(lp, 1, 10, 5, 1, "br2")
	L.R(lp, 2, 11, 3, 1, "br1")
	return L.outlined(lp)

# ================================================================== objetos das histórias do Osmar (vagas trocáveis)
const MINI3 := {
	"0": ["###", "#.#", "#.#", "#.#", "###"], "1": [".#.", "##.", ".#.", ".#.", "###"], "2": ["##.", "..#", ".#.", "#..", "###"],
	"9": ["###", "#.#", "###", "..#", "##."], "A": [".#.", "#.#", "###", "#.#", "#.#"], "B": ["##.", "#.#", "##.", "#.#", "##."],
	"T": ["###", ".#.", ".#.", ".#.", ".#."], "P": ["##.", "#.#", "##.", "#..", "#.."], "R": ["##.", "#.#", "##.", "#.#", "#.#"],
	"E": ["###", "#..", "##.", "#..", "###"], "F": ["###", "#..", "##.", "#..", "#.."], ".": ["...", "...", "...", "...", ".#."],
	"X": ["#.#", "#.#", ".#.", "#.#", "#.#"], "G": [".##", "#..", "#.#", "#.#", ".##"], "O": [".#.", "#.#", "#.#", "#.#", ".#."],
	"D": ["##.", "#.#", "#.#", "#.#", "##."], "N": ["#.#", "###", "###", "#.#", "#.#"], "S": [".##", "#..", ".#.", "..#", "##."],
	"M": ["#.#", "###", "###", "#.#", "#.#"], "L": ["#..", "#..", "#..", "#..", "###"], "H": ["#.#", "#.#", "###", "#.#", "#.#"],
	"C": [".##", "#..", "#..", "#..", ".##"], " ": ["...", "...", "...", "...", "..."],
}

func mini_text(img: Image, s: String, x: int, y: int, c, skip := 0.0, seed := 0) -> int:
	var gx := x
	for i in s.length():
		var g: Array = MINI3.get(s[i], MINI3[" "])
		for r in 5:
			for k in 3:
				if g[r][k] == "#" and hsh(gx + k, y + r, seed) >= skip:
					P(img, gx + k, y + r, c)
		gx += 4 if s[i] != "." else 2
	return gx

## vagas: id do objeto -> [x, y do canto de cima à esquerda (sprite), tamanho, sort_y (-1 = fica atrás de tudo da sala)]
const OBJ_SLOTS := {
	"obj_cement_sack": {"pos": Vector2i(57, 106), "size": Vector2i(47, 50), "frames": 3, "sort_y": -1,
		"onde": "pendurado num cabo de vassoura atravessado no vão do arco da ruína"},
	"obj_suitcase": {"pos": Vector2i(7, 159), "size": Vector2i(28, 20), "frames": 1, "sort_y": -1,
		"onde": "no nicho do pé esquerdo da ruína"},
	"obj_post_score": {"pos": Vector2i(88, 150), "size": Vector2i(40, 90), "frames": 1, "sort_y": 238,
		"onde": "solto no terraço, na frente do pé direito da ruína (perto da mureta esquerda); pés em (108,238), entra na ordem da gente"},
	"obj_step_sign": {"pos": Vector2i(540, 197), "size": Vector2i(26, 19), "frames": 1, "sort_y": -1,
		"onde": "no degrau de cima da escadaria, saída à direita"},
}

func obj_image(id: String, fr: int) -> Image:
	match id:
		"obj_cement_sack":
			return obj_cement_sack(fr)
		"obj_suitcase":
			return obj_suitcase()
		"obj_post_score":
			return obj_post_score()
		"obj_step_sign":
			return obj_step_sign()
	return L.blank(1, 1)

## saco de batata cheio de cimento: duro, sem barriga; BATATA desbotado e o carimbo laranja PREF. (a piada)
func obj_cement_sack(fr: int) -> Image:
	var img: Image = L.blank(47, 50)
	# cabo de vassoura atravessado no vão, envergado pelo peso
	for x in range(1, 46):
		var sag := int(round(2.0 * sin(float(x - 1) / 44.0 * PI)))
		P(img, x, 3 + sag, "br3")
		P(img, x, 4 + sag, "br1")
		P(img, x, 2 + sag, "ink")
		P(img, x, 5 + sag, "ink")
	var sw: int = [0, 1, -1][fr]
	# corda curta
	for y in range(6, 11):
		P(img, 23, y, "cream" if y % 2 else "g3")
		P(img, 22, y, "ink")
		P(img, 24, y, "ink")
	var s: Image = L.blank(27, 38)
	for y in range(3, 37):
		var t := (y - 3) / 33.0
		var hwid := 11.0 + t * 1.5
		for x in range(int(round(13.5 - hwid)), int(round(13.5 + hwid))):
			var c := "cream"
			if (x + y) % 2 == 0 and hsh(x, y, 80) > 0.5:
				c = "g3"
			if x < 13.5 - hwid + 3:
				c = "g3" if (x + y) % 2 else "g2"
			if x > 13.5 + hwid - 2:
				c = HR.rim if x > 13.5 + hwid - 1.5 and HR.rim != "white" else "white" if x > 13.5 + hwid - 1.5 else "cream"
			if y > 33:
				c = "g2"   # pó de cimento escorrido na costura
			P(s, x, y, c)
	# boca franzida e amarrada
	L.R(s, 10, 0, 7, 4, "g3")
	L.R(s, 11, 0, 5, 1, "cream")
	L.R(s, 9, 3, 9, 2, "br2")
	P(s, 9, 3, "br3")
	# listra vermelha desbotada e BATATA desbotado
	for x in 27:
		for y in [8, 9]:
			if s.get_pixel(x, y).a > 0.0 and (x + y) % 3 != 0:
				P(s, x, y, "r1")
	mini_text(s, "BATATA", 2, 12, "g2", 0.2, 81)
	# carimbo laranja PREF. torto embaixo
	L.R(s, 4, 22, 19, 9, "ds3")
	L.R(s, 5, 23, 17, 7, "cream")
	mini_text(s, "PREF.", 6, 24, "ds3", 0.0, 82)
	P(s, 5, 23, "ds3")
	# rasgo mostrando o cimento duro e escorrido de pó
	for p in [[21, 14], [22, 15], [21, 16], [22, 17], [3, 33], [4, 34]]:
		P(s, p[0], p[1], "g1")
	for x in range(6, 22, 3):
		P(s, x, 37, "g2")
	var so = L.outlined(s)
	blend(img, so, 10 + sw, 10)
	return img

## mala dura com 2 bandeiras inventadas e o triângulo amarelo de "cuidado, degrau"
func obj_suitcase() -> Image:
	var m: Image = L.blank(26, 18)
	L.R(m, 0, 3, 26, 15, "ink")
	L.R(m, 1, 4, 24, 13, "br1")
	L.R(m, 1, 4, 24, 2, "br2")
	L.R(m, 1, 15, 24, 2, "br0")
	L.R(m, 1, 7, 24, 1, "br0")
	L.R(m, 10, 0, 7, 1, "ink")
	P(m, 10, 1, "ink")
	P(m, 16, 1, "ink")
	L.R(m, 11, 1, 5, 2, "br0")
	# etiqueta pendurada na alça
	P(m, 17, 2, "cream")
	P(m, 18, 3, "cream")
	# cantos rachados e a fita cinza num canto
	for c in [Vector2i(1, 4), Vector2i(23, 15)]:
		L.R(m, c.x, c.y, 2, 2, "st2")
	P(m, 23, 4, "br0")
	P(m, 24, 5, "br0")
	L.R(m, 1, 13, 5, 2, "g2")
	P(m, 2, 13, "g3")
	# adesivo 1: listras com estrela (inventada)
	L.R(m, 2, 9, 7, 5, "white")
	L.R(m, 3, 10, 5, 1, "r2")
	L.R(m, 3, 12, 5, 1, "r2")
	P(m, 3, 10, "b1")
	P(m, 3, 11, "b1")
	P(m, 4, 10, "b1")
	# adesivo 2: verde com estrela amarela
	L.R(m, 10, 9, 6, 5, "gr2")
	P(m, 12, 11, "y1")
	P(m, 13, 11, "y1")
	P(m, 12, 10, "y1")
	P(m, 13, 12, "y1")
	# adesivo 3: triângulo amarelo de cuidado com o boneco caindo
	for r in 6:
		var hwid := r
		for k in range(-hwid, hwid + 1):
			var c := "y1"
			if r == 5 or absf(k) == hwid:
				c = "ink"
			P(m, 20 + k, 8 + r, c)
	P(m, 21, 10, "ink")   # cabeça
	P(m, 20, 11, "ink")   # corpo inclinado
	P(m, 19, 12, "ink")
	P(m, 21, 12, "ink")   # perna no ar
	return m

## poste de madeira de verdade, mais alto que o Osmar, com o placar 212 x 0 (o 0 repintado)
func obj_post_score() -> Image:
	var img: Image = L.blank(40, 90)
	var x0 := 16
	var sun_right := SUN.x > 108
	for y in range(4, 86):
		for x in range(x0, x0 + 8):
			var c := "br1"
			var fx := x - x0
			if (fx >= 5 and sun_right) or (fx <= 2 and not sun_right):
				c = "br2"
			if (fx == 7 and sun_right) or (fx == 0 and not sun_right):
				c = HR.rim if HR.rim != "white" else "br3"
			if (fx <= 1 and sun_right) or (fx >= 6 and not sun_right):
				c = "br0"
			# fibra
			if vn(x * 2.0 + y * 0.08, 90) > 0.72 and c != HR.rim:
				c = "br0"
			P(img, x, y, c)
	# topo cortado torto
	for x in range(x0, x0 + 8):
		P(img, x, 4 + (x - x0) / 3, "br3")
		for y in range(0, 4 + (x - x0) / 3):
			img.set_pixel(x, y, Color(0, 0, 0, 0))
	# lascas na altura do queixo (onde ele bateu): madeira clara aparecendo
	for p in [[x0 + 1, 34], [x0 + 2, 35], [x0 + 1, 36], [x0 + 6, 33], [x0 + 5, 34], [x0 + 3, 37]]:
		P(img, p[0], p[1], "y0")
	P(img, x0 - 1, 35, "br2")
	P(img, x0 + 8, 34, "br3")
	# corda de pegada desfiada no peito
	for y in range(44, 52):
		for x in range(x0 - 1, x0 + 9):
			var c := "cream" if posmod(x + y, 3) != 0 else "g3"
			P(img, x, y, c)
	for p in [[x0 - 2, 52], [x0 - 2, 53], [x0 - 3, 55], [x0 + 9, 51], [x0 + 10, 53], [x0 + 3, 52], [x0 + 3, 54]]:
		P(img, p[0], p[1], "cream")
	# tábua do placar na altura dos olhos
	var bx := 1
	var by := 13
	L.R(img, bx, by, 38, 15, "br2")
	L.R(img, bx + 1, by + 1, 36, 13, "cream")
	L.R(img, bx + 1, by + 12, 36, 1, "g3")
	# camadas de tinta do 0 repintado (borrões em volta)
	L.R(img, bx + 27, by + 2, 9, 10, "white")
	P(img, bx + 26, by + 3, "white")
	P(img, bx + 36, by + 9, "white")
	# 212 em fonte grande, x pequeno, 0 grosso
	L.text(img, "212", bx + 3, by + 3, "ink", 1)
	P(img, bx + 22, by + 6, "r1")
	P(img, bx + 24, by + 6, "r1")
	P(img, bx + 23, by + 7, "r1")
	P(img, bx + 22, by + 8, "r1")
	P(img, bx + 24, by + 8, "r1")
	for y in 8:
		for x in 7:
			var edge := x <= 1 or x >= 5 or y == 0 or y == 7
			if edge and not ((x == 0 or x == 6) and (y == 0 or y == 7)):
				P(img, bx + 28 + x, by + 2 + y, "ink")
	# pregos
	for p in [[bx + 1, by + 1], [bx + 36, by + 1], [bx + 1, by + 13], [bx + 36, by + 13]]:
		P(img, p[0], p[1], "st3")
	var out = L.outlined(img)
	# sombra de contato no chão (dither)
	for x in range(8, 32):
		for y in range(86, 90):
			var u := (x - 20.0) / 12.0
			var v := (y - 87.5) / 2.2
			if u * u + v * v < 1.0 and out.get_pixel(x, y).a == 0.0 and (x + y) % 2 == 0:
				P(out, x, y, "d1")
	# pedras de calço no pé
	L.R(out, x0 - 3, 85, 3, 2, "g1")
	L.R(out, x0 + 8, 84, 3, 3, "g2")
	P(out, x0 + 9, 84, "g3")
	return out

## placa "900" no degrau de cima da escadaria (branca, letras pretas; a linha pequena embaixo é só um rabisco)
func obj_step_sign() -> Image:
	var img: Image = L.blank(26, 19)
	# pernas de apoio
	L.R(img, 4, 12, 2, 7, "br1")
	L.R(img, 20, 12, 2, 7, "br1")
	L.R(img, 1, 0, 24, 14, "br2")
	L.R(img, 2, 1, 22, 12, "white")
	L.R(img, 2, 11, 22, 2, "cream")
	L.text(img, "900", 4, 2, "ink", 1)
	# linha pequena embaixo ("AGORA PODE APANHAR"), ilegível em 1x de propósito
	for x in range(4, 22):
		if hsh(x, 0, 91) > 0.3:
			P(img, x, 11, "g1")
	P(img, 3, 2, "st3")
	P(img, 22, 2, "st3")
	return L.outlined(img)

# ================================================================== vaga-lumes (noite; 24 quadros)
const FF_RECT := Rect2i(0, 120, 640, 210)
func make_fireflies(fr: int) -> Image:
	var img: Image = L.blank(FF_RECT.size.x, FF_RECT.size.y)
	for i in 56:
		# moram nos cantos com mato: ruína, beira esquerda, perto da escadaria e do mastro (longe do alvo)
		var zone: int = i % 4
		var cx = [40.0, 110.0, 560.0, 610.0][zone] + (hsh(i, 1, 95) - 0.5) * 80.0
		var cy = [150.0, 250.0, 200.0, 290.0][zone] + (hsh(i, 2, 95) - 0.5) * 60.0
		var t := float(fr) / 24.0 * TAU
		var ph := hsh(i, 3, 95) * TAU
		var x := int(cx + 6.0 * sin(t + ph) + 3.0 * sin(2.0 * t + ph * 2.0))
		var y := int(cy + 4.0 * cos(t + ph * 1.3))
		var blink := posmod(fr + int(hsh(i, 4, 95) * 24.0), 24)
		if blink < 11:
			var c := "y2" if blink < 4 else ("gr3" if blink < 8 else "gr2")
			P(img, x - FF_RECT.position.x, y - FF_RECT.position.y, c)
			if blink < 2:
				for o in [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]:
					P(img, x + o.x - FF_RECT.position.x, y + o.y - FF_RECT.position.y, "gr2")
	return img


func temple_bag() -> Image:
	## saco do templo: couro antigo, escuro, amarrado com corda em 3 voltas (30x64 + contorno)
	var b: Image = L.blank(30, 64)
	var sun_right := SUN.x > 336
	for y in range(5, 64):
		var hwid := 14.0
		if y > 57:
			hwid = 14.0 - pow(y - 57, 1.4) * 0.9
		if y < 9:
			hwid = 10.0 + (y - 5)
		for x in range(int(round(15 - hwid)), int(round(15 + hwid))):
			var rx := (x + 0.5 - 15.0) / hwid
			var lit := rx if sun_right else -rx
			var c := "br1"
			if lit > 0.45:
				c = "br2"
			if lit > 0.82:
				c = HR.rim
			if lit < -0.55:
				c = "br0"
			if absf(rx - (0.28 if sun_right else -0.28)) < 0.07 and y > 10 and y < 56:
				c = "br3"   # brilho do couro gasto
			if x == 15 and y % 3 != 0 and y > 8:
				c = "br0"   # costura
			P(b, x, y, c)
	# remendo de couro mais novo com pontos
	L.R(b, 5, 38, 7, 8, "br2")
	for k in range(5, 12, 2):
		P(b, k, 38, "br0")
		P(b, k, 45, "br0")
	# gola amarrada
	L.R(b, 10, 0, 10, 6, "g3")
	for x in range(10, 20):
		for y in range(0, 6):
			if posmod(x + y, 3) == 0:
				P(b, x, y, "cream")
			elif posmod(x + y, 3) == 2:
				P(b, x, y, "g2")
	# 3 voltas de corda
	for yc in [16, 33, 50]:
		for x in range(0, 30):
			if b.get_pixel(x, yc).a == 0.0:
				continue
			for k in 3:
				var c := "cream" if posmod(x + k, 3) != 0 else "g2"
				P(b, x, yc + k, c)
		P(b, 0, yc + 1, "cream")
		P(b, 29, yc + 1, "cream")
	return L.outlined(b)

# ================================================================== gente (para escala)
var _cache := {}

func spr(id: String) -> Dictionary:
	return MAN.sprites.get(id, {})

func res_abs(r: String) -> String:
	return R + r.replace("res://", "")

func frame_of(id: String, q := 0) -> Image:
	var key := "%s#%d" % [id, q]
	if _cache.has(key):
		return _cache[key]
	var e := spr(id)
	var img := load_png(res_abs(str(e.file)))
	var fw := int(e.frame_size[0])
	var fh := int(e.frame_size[1])
	var n := maxi(img.get_width() / fw, 1)
	var out := img.get_region(Rect2i(posmod(q, n) * fw, 0, fw, fh))
	_cache[key] = out
	return out

func pivot_of(id: String) -> Vector2i:
	var e := spr(id)
	return Vector2i(int(e.pivot[0]), int(e.pivot[1])) if e.has("pivot") else GPIV

func _region(path: String, fw: int, fh: int, q: int) -> Image:
	var img := load_png(path)
	var n := maxi(img.get_width() / fw, 1)
	return img.get_region(Rect2i(posmod(q, n) * fw, 0, fw, fh))

func recolor_map(look: Array) -> Dictionary:
	var pb: Dictionary = MAN.by_data_id.disciple_palette
	var m := {}
	var fields := ["skin", "hair_color", "shorts_color"]
	for i in 3:
		var keys: Dictionary = pb["keys"][fields[i]]
		var ramp := {}
		for o in pb.options[fields[i]]:
			if o.id == look[i]:
				ramp = o.ramp
		for slot in keys:
			if ramp.has(slot):
				m[(keys[slot] as String).substr(1).to_lower()] = Color.html(ramp[slot])
	return m

func layered(id: String, q: int, look: Array) -> Image:
	var key := "L%s#%d" % [id, q]
	if _cache.has(key):
		return _cache[key]
	var e := spr(id)
	var fw := int(e.frame_size[0])
	var fh := int(e.frame_size[1])
	var lay: Dictionary = e.layers
	var body := _region(res_abs(lay.body), fw, fh, q)
	var head := _region(res_abs(lay.head.short), fw, fh, q)
	var mask := _region(res_abs(lay.front_mask), fw, fh, q)
	var rc := recolor_map(look)
	var out := Image.create_empty(fw, fh, false, Image.FORMAT_RGBA8)
	for y in fh:
		for x in fw:
			var c := body.get_pixel(x, y)
			var hc := head.get_pixel(x, y)
			if hc.a > 0.0:
				c = hc
			if mask.get_pixel(x, y).a > 0.0:
				c = body.get_pixel(x, y)
			if c.a > 0.0:
				var hx := c.to_html(false).to_lower()
				if rc.has(hx):
					c = rc[hx]
			out.set_pixel(x, y, c)
	_cache[key] = out
	return out

func people(q: int) -> Array:
	## [imagem, x, y, sort]
	var out := []
	var fq := q / 3
	out.append([layered("fighter_idle_disc_layered", fq % 4, CUR_LOOK), P_FIGHTER - GPIV, 272])
	out.append([frame_of("coach_idle_gym", (q / 4) % 4), P_COACH - pivot_of("coach_idle_gym"), 236])
	var s1 := frame_of("student_1", (q / 2) % 4)
	out.append([s1, Vector2i(390, 250) - pivot_of("student_1"), 250])
	var s3: Image = frame_of("student_3", (q / 2 + 1) % 4).duplicate()
	out.append([s3, Vector2i(530, 316) - pivot_of("student_3"), 316])
	return out

# ================================================================== luz da hora (noite sem modulate: troca de cor na paleta)
const T1 := {"white": "st3", "cream": "st3", "g3": "st3", "g2": "st2", "g1": "st1", "g0": "st0"}
const T2 := {"white": "st2", "cream": "st2", "g3": "st2", "g2": "st1", "g1": "st0", "g0": "d2", "d2": "d1"}

func hex_name(c: Color) -> String:
	if _names.is_empty():
		color_name(c)
	return _names.get(c.to_html(false), "")

## lvl > 0 = escurece lvl degraus (pedra vira pedra fria: cinza -> st), lvl < 0 = clareia
func night(c: Color, lvl: int) -> Color:
	if lvl == 0 or c.a == 0.0:
		return c
	if lvl < 0:
		return L.shade(c, -lvl)
	var nm := hex_name(c)
	if nm == "":
		return c
	var t: Dictionary = T1 if lvl == 1 else T2
	if t.has(nm):
		return L.col(t[nm])
	return L.shade(c, -lvl)

## luz dos lampiões: 0..2 degraus (com dither). Pôr do sol = halo pequeno (+1); madrugada/noite = halo grande + poça no chão.
func lamp_light(x: int, y: int) -> int:
	if not HR.lamps:
		return 0
	var big: bool = HR.dark > 0
	var v := 0.0
	for lx in LAMPS:
		var d := Vector2(x - lx, (y - 46) * 1.1).length()
		if big:
			v = maxf(v, clampf((50.0 - d) / 16.0, 0.0, 2.0))
			var p := Vector2((x - lx) / 96.0, (y - 233.0) / 24.0).length()
			v = maxf(v, clampf((1.0 - p) * 2.8, 0.0, 2.0))
		else:
			v = maxf(v, (15.0 - d) / 15.0 * 1.4)
	if not big:
		return 1 if v > bayer(x, y) else 0
	var b := int(floor(v))
	return clampi(b + (1 if v - b > bayer(x, y) else 0), 0, 2)

## front = terraço e peças da frente (escurece com a hora e acende perto dos lampiões); senão só o halo (+1)
func relight(img: Image, ox: int, oy: int, front: bool) -> void:
	if not HR.lamps and (not front or HR.dark == 0):
		return
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a == 0.0:
				continue
			var ll := lamp_light(x + ox, y + oy)
			var lvl: int
			if front:
				lvl = HR.dark - ll
			else:
				lvl = -mini(ll, 1)
			if lvl != 0:
				img.set_pixel(x, y, night(c, lvl))

# ================================================================== montagem
const FALL_RECT := Rect2i(206, 62, 46, 136)
const MIST_RECT := Rect2i(0, 150, 640, 36)
const BIRD_RECT := Rect2i(162, 62, 336, 62)
const BUNT_RECT := Rect2i(0, 26, 640, 40)
const BANNER_RECT := Rect2i(556, 12, 54, 38)
const LAMP_POS := [Vector2i(202, 39), Vector2i(430, 39)]   # canto de cima à esquerda do sprite 9x14
const LAMP_ANIM := [1, 1, 1, 2, 1, 1, 2, 2, 1, 1, 1, 1]
const SACK_ANIM := [0, 0, 1, 1, 0, 0, 2, 2]
const N_FALL := 6
const N_MIST := 24
const N_BIRDS := 48
const N_BUNT := 12
const N_BANNER := 8
const N_FF := 24

func crop(img: Image, r: Rect2i) -> Image:
	return img.get_region(r)

func build_layers() -> void:
	LY = {}
	_casters = []
	var sky := make_sky()
	relight(sky, 0, 0, false)
	LY.sky = sky
	LY.cirrus = make_cirrus()
	var far := make_far()
	var sea_back := billow_rows(0, 4)
	var sea_body := make_sea_body()
	var mid := make_mid()
	var valley := make_valley()
	var sea_front := billow_rows(4, 8)
	var vista: Image = L.blank(W, H)
	for lay in [far[0], far[1], sea_back, sea_body, mid, valley, sea_front]:
		blend(vista, lay, 0, 0)
	relight(vista, 0, 0, false)
	LY.vista = vista
	# para a prancha de camadas
	LY.far1 = far[0]
	LY.far2 = far[1]
	LY.sea_back = sea_back
	LY.mid = mid
	LY.valley = valley
	LY.sea_front = sea_front
	# cachoeira: recorte já com o paredão, o vale e as nuvens da frente por cima (opaco abaixo da crista)
	LY.fall = []
	for q in N_FALL:
		var f: Image = L.blank(W, H)
		blend(f, mid, 0, 0)
		blend(f, make_fall(q), 0, 0)
		blend(f, valley, 0, 0)
		blend(f, sea_front, 0, 0)
		var fc := crop(f, FALL_RECT)
		relight(fc, FALL_RECT.position.x, FALL_RECT.position.y, false)
		LY.fall.append(fc)
	LY.mist = []
	for i in N_MIST:
		LY.mist.append(crop(make_mist(i * 2), MIST_RECT))
	LY.birds = []
	if HR.birds:
		for q in N_BIRDS:
			LY.birds.append(crop(make_birds(q), BIRD_RECT))
	var terr := make_terrace()
	relight(terr, 0, 0, true)
	LY.terrace = terr
	LY.bunting = []
	for q in N_BUNT:
		var b := crop(make_bunting(q), BUNT_RECT)
		relight(b, BUNT_RECT.position.x, BUNT_RECT.position.y, true)
		LY.bunting.append(b)
	LY.banner = []
	for q in N_BANNER:
		var b := crop(make_banner(q), BANNER_RECT)
		relight(b, BANNER_RECT.position.x, BANNER_RECT.position.y, true)
		LY.banner.append(b)
	LY.obj = {}
	for id in OBJ_SLOTS:
		var arr := []
		for fr in OBJ_SLOTS[id].frames:
			var o := obj_image(id, fr)
			var p: Vector2i = OBJ_SLOTS[id].pos
			relight(o, p.x, p.y, true)
			arr.append(o)
		LY.obj[id] = arr
	LY.ff = []
	if HR.ff:
		for i in N_FF:
			LY.ff.append(make_fireflies(i))
	LY.bag = temple_bag()
	relight(LY.bag, P_BAG.x - 16, P_BAG.y - 1, true)

func compose(q: int, with_people: bool, show_bag := true) -> Image:
	var im: Image = LY.sky.duplicate()
	var sh := (q / 8) % W
	blend(im, LY.cirrus, sh, 0)
	blend(im, LY.cirrus, sh - W, 0)
	blend(im, LY.vista, 0, 0)
	blend(im, LY.fall[q % N_FALL], FALL_RECT.position.x, FALL_RECT.position.y)
	blend(im, LY.mist[(q / 2) % N_MIST], MIST_RECT.position.x, MIST_RECT.position.y)
	if not LY.birds.is_empty():
		blend(im, LY.birds[q % N_BIRDS], BIRD_RECT.position.x, BIRD_RECT.position.y)
	blend(im, LY.terrace, 0, 0)
	for id in OBJ_SLOTS:
		if OBJ_SLOTS[id].sort_y < 0:
			var arr: Array = LY.obj[id]
			var fr: int = SACK_ANIM[(q / 3) % SACK_ANIM.size()] if arr.size() > 1 else 0
			blend(im, arr[fr], OBJ_SLOTS[id].pos.x, OBJ_SLOTS[id].pos.y)
	for i in LAMP_POS.size():
		var fr: int = LAMP_ANIM[(q + i * 5) % LAMP_ANIM.size()] if HR.lamps else 0
		blend(im, lamp_sprite(fr), LAMP_POS[i].x, LAMP_POS[i].y)
	blend(im, LY.bunting[q % N_BUNT], BUNT_RECT.position.x, BUNT_RECT.position.y)
	blend(im, LY.banner[q % N_BANNER], BANNER_RECT.position.x, BANNER_RECT.position.y)
	var items := []
	if show_bag:
		# saco do templo: provisório (o aparelho bag_temple é outra peça)
		var bx: int = [0, 0, 1, 0, 0, -1][(q / 4) % 6]
		for y in range(BEAM_Y + 10, P_BAG.y + 1):
			var t := float(y - BEAM_Y - 10) / float(P_BAG.y - BEAM_Y - 10)
			var x := P_BAG.x + int(round(bx * t))
			P(im, x - 1, y, "cream" if y % 3 else "br3")
			P(im, x, y, "br3" if y % 3 else "cream")
			P(im, x - 2, y, "ink")
			P(im, x + 1, y, "ink")
		items.append([LY.bag, Vector2i(P_BAG.x - 16 + bx, P_BAG.y - 1), 253, false])
	for id in OBJ_SLOTS:
		if OBJ_SLOTS[id].sort_y >= 0:
			items.append([LY.obj[id][0], OBJ_SLOTS[id].pos, OBJ_SLOTS[id].sort_y, false])
	if with_people:
		for p in people(q):
			items.append([p[0], p[1], p[2], true])
	items.sort_custom(func(a, b): return a[2] < b[2])
	var fs := frame_of("floor_shadow")
	for it in items:
		if it[3]:
			var px: Vector2i = it[1] + GPIV
			blend(im, fs, px.x - 16, px.y - 5)
	for it in items:
		blend(im, it[0], it[1].x, it[1].y)
	if not LY.ff.is_empty():
		blend(im, LY.ff[(q / 2) % N_FF], FF_RECT.position.x, FF_RECT.position.y)
	return im

## troca entre duas horas por dither ordenado 4x4: k de 0 a 16 pixels de cada bloco 4x4 já mostram a hora nova
func dither_mix(a: Image, b: Image, k: int) -> Image:
	var out: Image = a.duplicate()
	if k <= 0:
		return out
	if k >= 16:
		return b.duplicate()
	for y in H:
		for x in W:
			if L.BAYER[y % 4][x % 4] < k:
				out.set_pixel(x, y, b.get_pixel(x, y))
	return out

func dither_mask(k: int) -> Image:
	var m: Image = L.blank(W, H)
	for y in H:
		for x in W:
			if L.BAYER[y % 4][x % 4] < k:
				m.set_pixel(x, y, Color(1, 1, 1, 1))
	return m

func hud_strip(im: Image) -> void:
	## HUD aproximado (o de verdade é do UI/UX)
	L.R(im, 0, 0, 640, 18, "d1")
	L.text(im, "TREINO 9,2T  +31,5B/S   $ 4,1B", 6, 5, "gr3", 1)
	L.text_right(im, "TEMPLO NA MONTANHA: TREINO X16", 634, 5, "y1", 1)
	L.R(im, 0, 330, 640, 30, "d1")
	L.R(im, 0, 330, 640, 1, "d2")
	for i in 4:
		L.button(im, 92 + i * 92, 336, 86, 18, "r1" if i == 0 else "d2", ["SACO", "ESTEIRA", "CORDA", "PERA"][i])
	L.button(im, 510, 334, 100, 22, "r2", "PASSAR O POSTO")

# ================================================================== pranchas
func make_layers_sheet() -> void:
	var names := ["sky", "cirrus", "far1", "far2", "sea_back", "mid", "valley", "sea_front", "terrace"]
	var labels := ["1 CÉU (GRADIENTE + SOL)", "2 CIRROS (ANDAM)", "3 CORDILHEIRA LONGE", "4 CORDILHEIRA PERTO",
		"5 MAR DE NUVENS (TRÁS)", "6 PAREDÃO DA CACHOEIRA + ENCOSTA DE MATA", "7 VALE COM O RIO", "8 MAR DE NUVENS (FRENTE)", "9 TERRAÇO"]
	var cw := 320
	var chh := 180
	var sheet: Image = L.blank(cw * 3 + 40, (chh + 20) * 3 + 30)
	L.R(sheet, 0, 0, sheet.get_width(), sheet.get_height(), "d1")
	label(sheet, "TEMPLO 9C1 - CAMADAS DE PARALAXE (TARDE), METADE DO TAMANHO", 10, 8, "y1")
	for i in names.size():
		var lay: Image = LY[names[i]]
		var cell: Image = L.blank(W, H)
		L.R(cell, 0, 0, W, H, "g0")
		for y in range(0, H, 16):
			for x in range(0, W, 16):
				if (x / 16 + y / 16) % 2 == 0:
					L.R(cell, x, y, 16, 16, "g1")
		blend(cell, lay, 0, 0)
		cell.resize(cw, chh, Image.INTERPOLATE_NEAREST)
		var cx := 10 + (i % 3) * (cw + 10)
		var cy := 26 + (i / 3) * (chh + 20)
		blend(sheet, cell, cx, cy + 12)
		label(sheet, labels[i], cx, cy + 2, "cream")
	sheet.save_png(MOCK + "fase9c1_templo_camadas_tarde.png")

func make_board(scenes: Dictionary) -> void:
	var BW := 1312
	var BH := 2240
	var b: Image = L.blank(BW, BH)
	L.R(b, 0, 0, BW, BH, "ink")
	L.text(b, "FASE 9C1 - AMOSTRA DO TEMPLO NA MONTANHA", 16, 10, "y1", 2, "d1")
	label(b, "O LUGAR DAS HISTÓRIAS DO OSMAR, NO ALTO DA SERRA, QUE A ESCOLA REFORMA E OCUPA. PEDRA VELHA COM MUSGO + MADEIRA NOVA DA REFORMA.", 16, 32, "cream")
	# 1) cena principal x2 com HUD
	blend(b, scaled(scenes["hud"], 2), 16, 48)
	label(b, "1. A CENA NO JOGO (640X360 AMPLIADA 2X), PÔR DO SOL, COM HUD APROXIMADO: LUTADOR NO SACO, OSMAR, 2 ALUNOS. ALVO E PONTOS IGUAIS AOS DO COMPLEXO.", 16, 772, "g3")
	# 2) manhã x1 + complexo x1
	var y2 := 796
	label(b, "2. OUTRA HORA DO DIA: NASCER DO SOL DENTRO DO ARCO", 16, y2, "y1")
	blend(b, scenes["manha"], 16, y2 + 14)
	label(b, "3. LADO A LADO COM O COMPLEXO (MESMA TELA, 1X)", 672, y2, "y1")
	var comp := load_png(MOCK + "fase8b2_complexo.png")
	var t1: Image = scenes["hud"].duplicate()
	blend(b, comp, 672, y2 + 14)
	# 3) templo 1x ao lado (abaixo) para comparação direta
	var y3 := y2 + 14 + 360 + 8
	blend(b, scenes["tarde"], 16, y3)
	blend(b, t1, 672, y3)
	label(b, "ACIMA: COMPLEXO (SALA FECHADA). ABAIXO: TEMPLO (ABERTO, COM VISTA).", 672, y3 + 362, "g3")
	label(b, "ACIMA: MANHÃ. ABAIXO: PÔR DO SOL SEM HUD.", 16, y3 + 362, "g3")
	# 4) objetos das histórias do Osmar, zoom 4x
	var y4 := y3 + 380
	label(b, "4. OBJETOS DAS HISTÓRIAS DO OSMAR (LISTA FINAL DO ROTEIRISTA, RECORTADOS DA CENA, ZOOM 4X/2X). CADA UM É UMA CAMADA TROCÁVEL.", 16, y4, "y1")
	var tarde: Image = scenes["tarde"]
	var objs := [
		[Rect2i(55, 104, 51, 54), "SACO DE CIMENTO (CARIMBO PREF.)", "O CIMENTO DO TELHADO.", "ESTÁ AQUI DENTRO."],
		[Rect2i(5, 157, 32, 24), "MALA: 2 BANDEIRAS + CUIDADO DEGRAU", "TRÊS PAÍSES: DOIS NOCAUTES", "E UMA ESCADA"],
		[Rect2i(84, 148, 48, 96), "POSTE DE MADEIRA: 212 X 0", "OUTRO POSTE.", "PLACAR: POSTE 212, OSMAR 0"],
		[Rect2i(534, 186, 38, 34), "PLACA DO DEGRAU 900", "DEGRAU 900:", "AGORA PODE APANHAR."],
	]
	var ox := 16
	for o in objs:
		var r: Rect2i = o[0]
		var z := 4 if r.size.y <= 60 else 3
		var crop := tarde.get_region(r)
		var zi := scaled(crop, z)
		L.R(b, ox - 2, y4 + 16, zi.get_width() + 4, zi.get_height() + 4, "g1")
		blend(b, zi, ox, y4 + 18)
		var ty := y4 + 24 + zi.get_height()
		label(b, o[1], ox, ty, "cream")
		label(b, o[2], ox, ty + 11, "g3")
		label(b, o[3], ox, ty + 22, "g3")
		ox += maxi(zi.get_width(), L.text_w(o[2])) + 24
	# 5) animações: tiras de quadros
	var y5 := y4 + 350
	label(b, "5. VIDA AMBIENTE (QUADROS 2X; O GIF MOSTRA TUDO JUNTO): CACHOEIRA, BANDEIRA, BANDEIROLAS. TAMBÉM: CIRROS, NÉVOA, PÁSSAROS, LAMPIÕES, SACOS.", 16, y5, "y1")
	var strips := [[Rect2i(208, 66, 44, 124), "CACHOEIRA", [0, 1, 2, 3]], [Rect2i(556, 14, 56, 40), "BANDEIRA", [0, 2, 4, 6]],
		[Rect2i(184, 30, 116, 40), "BANDEIROLAS", [0, 4]]]
	var sx := 16
	for st in strips:
		var r: Rect2i = st[0]
		label(b, st[1], sx, y5 + 16, "cream")
		var k := 0
		for q in st[2]:
			var fr := compose(q, false).get_region(r)
			var zf := scaled(fr, 2)
			blend(b, zf, sx + k * (zf.get_width() + 4), y5 + 28)
			k += 1
		sx += k * (r.size.x * 2 + 4) + 20
	b.save_png(MOCK + "fase9c1_amostra_templo.png")


# ================================================================== saídas
## amostra (mantém os nomes dos mockups aprovados: tarde = pôr do sol, manha = manhã)
func run_amostra(frames_dir: String) -> void:
	var scenes := {}
	var layers_tarde := {}
	for h in ["tarde", "manha"]:
		set_hour(h)
		build_layers()
		if h == "tarde":
			layers_tarde = LY
		scenes[h] = compose(0, true)
		scenes[h].save_png(MOCK + "fase9c1_templo_%s.png" % h)
		scaled(scenes[h], 2).save_png(MOCK + "fase9c1_templo_%s_x2.png" % h)
		if frames_dir != "":
			for q in NFR:
				compose(q, true).save_png(frames_dir + "%s_%03d.png" % [h, q])
		if h == "tarde":
			scenes["vazio"] = compose(0, false, false)
			scenes["hud"] = compose(0, true)
			hud_strip(scenes["hud"])
			scenes["vazio"].save_png(MOCK + "fase9c1_templo_tarde_vazio.png")
	set_hour("tarde")
	LY = layers_tarde
	make_layers_sheet()
	make_board(scenes)

## arte final: grava os sprites em assets/sprites/temple/, o registro para o manifest e a prancha do ciclo
const OUT_REL := "assets/sprites/temple/"
var REG := {}

func _reg(id: String, img: Image, frames: Array, fps: float, extra := {}) -> void:
	var fw := (frames[0] as Image).get_width()
	var fh := (frames[0] as Image).get_height()
	var sheet: Image = L.blank(fw * frames.size(), fh)
	for i in frames.size():
		blend(sheet, frames[i], i * fw, 0)
	if img != null:
		sheet = img
	sheet.save_png(R + OUT_REL + id + ".png")
	var e := {"rel": "temple/" + id + ".png", "frame_size": [fw, fh], "frames": frames.size(), "fps": fps, "pivot": [0, 0]}
	e.merge(extra, true)
	REG[id] = e

func run_final(frames_dir: String, write_assets: bool) -> void:
	DirAccess.make_dir_recursive_absolute(R + OUT_REL)
	var keys := {}
	var layers := {}
	for h in ORDER:
		set_hour(h)
		build_layers()
		layers[h] = LY
		keys[h] = compose(0, true)
		keys[h].save_png(MOCK + "fase9c1_templo_hora_%s.png" % h)
		if write_assets:
			_export_hour(h)
		print("9c1 templo: hora ", h, " pronta")
	if write_assets:
		_reg("temple_lamp", null, [lamp_sprite(0), lamp_sprite(1), lamp_sprite(2)], 8.0,
			{"positions": {"lamp_1": [LAMP_POS[0].x, LAMP_POS[0].y], "lamp_2": [LAMP_POS[1].x, LAMP_POS[1].y]},
			"anim": {"off": [0], "on": LAMP_ANIM}, "z": -38,
			"note": "Fase 9c1: lampião (9x14) pendurado na viga. 0 apagado, 1-2 aceso. O halo já está pintado nas camadas da hora (dawn, sunset, night)."})
		for k in 17:
			var m := dither_mask(k)
			var id := "temple_dither_%02d" % k
			m.save_png(R + OUT_REL + id + ".png")
			REG[id] = {"rel": "temple/" + id + ".png", "frame_size": [W, H], "frames": 1, "fps": 0.0, "pivot": [0, 0],
				"note": "Fase 9c1: máscara da troca de hora (Bayer 4x4): %d de 16 pixels de cada bloco 4x4 opacos." % k}
		var f := FileAccess.open(R + "tools/art/fase9c1_templo_sprites.json", FileAccess.WRITE)
		f.store_string(JSON.stringify(REG, "\t", true))
		f.close()
	make_cycle_board(keys, layers)
	if frames_dir != "":
		make_cycle_frames(layers, frames_dir)

func _export_hour(h: String) -> void:
	var note := "Fase 9c1: templo, hora %s (%s). Ver direcao-visual.md §48." % [h, HR.pt]
	_reg("temple_sky_" + h, null, [LY.sky], 0.0, {"pos": [0, 0], "z": -100, "note": note + " Céu, astro e estrelas (opaco)."})
	_reg("temple_cirrus_" + h, null, [LY.cirrus], 0.0, {"pos": [0, 0], "z": -99, "scroll_px_per_s": 1.25,
		"note": note + " Cirros: andam 1 px a cada 0,8 s para a direita; desenhar 2 vezes (x e x-640)."})
	_reg("temple_vista_" + h, null, [LY.vista], 0.0, {"pos": [0, 0], "z": -98, "note": note + " Serra, mar de nuvens, paredão, vale."})
	_reg("temple_fall_" + h, null, LY.fall, 10.0, {"pos": [FALL_RECT.position.x, FALL_RECT.position.y], "z": -97, "loop": true,
		"note": note + " Cachoeira (recorte com o paredão e as nuvens da frente já por cima)."})
	_reg("temple_mist_" + h, null, LY.mist, 5.0, {"pos": [MIST_RECT.position.x, MIST_RECT.position.y], "z": -96, "loop": true})
	if not LY.birds.is_empty():
		_reg("temple_birds_" + h, null, LY.birds, 10.0, {"pos": [BIRD_RECT.position.x, BIRD_RECT.position.y], "z": -95, "loop": true})
	_reg("temple_terrace_" + h, null, [LY.terrace], 0.0, {"pos": [0, 0], "z": -90,
		"note": note + " Terraço: chão, parapeito, ruína, pilares, viga (ganchos 258 e 336), mastro."})
	for id in OBJ_SLOTS:
		var o: Dictionary = OBJ_SLOTS[id]
		var spr_id := "temple_%s_%s" % [id, h]
		var arr: Array = LY.obj[id]
		var ex := {"pos": [o.pos.x, o.pos.y], "z": -80 if o.sort_y < 0 else 0, "spot": "temple_%s_spot" % id,
			"hover_rect": [o.pos.x, o.pos.y, (arr[0] as Image).get_width(), (arr[0] as Image).get_height()]}
		if o.sort_y >= 0:
			ex["sort_y"] = o.sort_y
		if arr.size() > 1:
			ex["anim"] = {"idle": SACK_ANIM}
		_reg(spr_id, null, arr, 10.0 / 3.0 if arr.size() > 1 else 0.0, ex)
	_reg("temple_bunting_" + h, null, LY.bunting, 10.0, {"pos": [BUNT_RECT.position.x, BUNT_RECT.position.y], "z": -36, "loop": true})
	_reg("temple_banner_" + h, null, LY.banner, 10.0, {"pos": [BANNER_RECT.position.x, BANNER_RECT.position.y], "z": -35, "loop": true})
	if not LY.ff.is_empty():
		_reg("temple_fireflies_" + h, null, LY.ff, 5.0, {"pos": [FF_RECT.position.x, FF_RECT.position.y], "z": 50, "loop": true,
			"note": note + " Vaga-lumes: na frente de tudo (cantos, longe do alvo)."})

## prancha: as 6 horas lado a lado + uma troca em degraus + os objetos
func make_cycle_board(keys: Dictionary, layers: Dictionary) -> void:
	var BW := 1312
	var BH := 1610
	var b: Image = L.blank(BW, BH)
	L.R(b, 0, 0, BW, BH, "ink")
	L.text(b, "FASE 9C1 - TEMPLO NA MONTANHA: O DIA PASSANDO", 16, 10, "y1", 2, "d1")
	label(b, "6 HORAS-CHAVE, CADA UMA UM JOGO DE CAMADAS NA PALETA. A TROCA É POR DITHER 4X4 EM 16 DEGRAUS (SEM MODULATE). SÓ VISUAL.", 16, 32, "cream")
	for i in ORDER.size():
		var h: String = ORDER[i]
		var cx := 16 + (i % 2) * 656
		var cy := 50 + (i / 2) * 384
		blend(b, keys[h], cx, cy + 12)
		label(b, "%d. %s (%s)" % [i + 1, HOURS[h].pt, h], cx, cy, "y1")
	# troca em degraus: pôr do sol -> noite, recorte do meio
	var ty := 50 + 3 * 384 + 4
	label(b, "TROCA PÔR DO SOL -> NOITE EM DEGRAUS (0, 4, 8, 12 E 16 DE 16), RECORTE 1X DO MEIO DA TELA, E O MESMO RECORTE AMPLIADO 3X.", 16, ty, "y1")
	var r := Rect2i(170, 20, 240, 200)
	var kx := 16
	for k in [0, 4, 8, 12, 16]:
		var m := dither_mix(keys["sunset"], keys["night"], k)
		blend(b, m.get_region(Rect2i(r.position, Vector2i(240, 200))), kx, ty + 14)
		label(b, "%d/16" % k, kx, ty + 216, "cream")
		kx += 252
	var z := scaled(dither_mix(keys["sunset"], keys["night"], 8).get_region(Rect2i(180, 40, 80, 50)), 3)
	# (o ampliado fica embaixo do 8/16)
	blend(b, z, 16 + 2 * 252, ty + 230)
	label(b, "8/16 AMPLIADO 3X", 16 + 2 * 252, ty + 384, "g3")
	label(b, "MADRUGADA E NOITE: LAMPIÕES ACESOS", 16, ty + 240, "cream")
	label(b, "COM POÇA DE LUZ NO CHÃO, LUZES DA", 16, ty + 252, "cream")
	label(b, "CIDADE NO VALE E NA ENCOSTA,", 16, ty + 264, "cream")
	label(b, "VAGA-LUMES (NOITE), CACHOEIRA SEMPRE", 16, ty + 276, "cream")
	label(b, "CORRENDO. PEDRA VIRA PEDRA FRIA (ST).", 16, ty + 288, "cream")
	label(b, "GENTE NÃO ESCURECE (SEM MODULATE):", 16, ty + 306, "g3")
	label(b, "FICA COMO LUZ DE PALCO.", 16, ty + 318, "g3")
	b.save_png(MOCK + "fase9c1_templo_ciclo.png")

## quadros do GIF: ciclo acelerado (cada hora parada 10 quadros + troca de 16 degraus), com a vida ambiente andando
func make_cycle_frames(layers: Dictionary, dir: String) -> void:
	var n := 0
	var q := 0
	for i in ORDER.size():
		var h: String = ORDER[i]
		var nx: String = ORDER[(i + 1) % ORDER.size()]
		for s in 10:
			LY = layers[h]
			set_hour(h)
			compose(q, true).save_png(dir + "ciclo_%04d.png" % n)
			n += 1
			q += 1
		for k in range(1, 17):
			set_hour(h)
			LY = layers[h]
			var a := compose(q, true)
			set_hour(nx)
			LY = layers[nx]
			var bb := compose(q, true)
			dither_mix(a, bb, k).save_png(dir + "ciclo_%04d.png" % n)
			n += 1
			q += 1
	print("9c1 templo: ", n, " quadros do ciclo em ", dir)
