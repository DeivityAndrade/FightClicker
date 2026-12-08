extends SceneTree
## Fase 9c1 (Diretor de Arte): AMOSTRA do TEMPLO NA MONTANHA (local 5) para o dono aprovar ANTES do cenário completo.
## PLACEHOLDER gerado por código, 100% original (nada de templo de filme ou de outro jogo).
##
## Rodar de uma pasta temporária com project.godot vazio (não dispara import no projeto):
##   godot --headless --path <tmp> --script <repo>/tools/art/make_amostra_fase9c1_templo.gd -- <repo> [--frames <pasta>]
## --frames <pasta>: grava também os NFR quadros da animação ambiente (tarde e manhã) em PNG, para o ffmpeg montar o GIF:
##   ffmpeg -framerate 10 -i <pasta>/tarde_%03d.png -vf "scale=iw*2:ih*2:flags=neighbor,split[a][b];[a]palettegen=reserve_transparent=0[p];[b][p]paletteuse=dither=none" -loop 0 docs/arte/mockups/fase9c1_templo_vivo_tarde.gif
##
## Grava em docs/arte/mockups/:
##   fase9c1_amostra_templo.png        prancha ampliada (cena x2 com HUD, manhã, comparação com o complexo, camadas, objetos, animações)
##   fase9c1_templo_tarde.png / _x2    cena completa 640x360 (pôr do sol) com o lutador, o Osmar e 2 alunos, sem HUD
##   fase9c1_templo_manha.png / _x2    a mesma cena ao nascer do sol (sol dentro do arco)
##   fase9c1_templo_camadas_tarde.png  as camadas de paralaxe separadas
##
## Cena = camadas (de trás para a frente): céu, cirros (andam), cordilheira longe, cordilheira perto, mar de nuvens de trás,
## paredão da cachoeira + encosta de mata com araucárias, vale (buraco nas nuvens com o rio), mar de nuvens da frente, névoa (anda),
## cachoeira (anima), pássaros (animam), terraço (chão, parapeito, ruína com arco, pilares, viga), bandeirolas e bandeira
## (animam), lampiões (piscam), saco de cimento e saco do templo (balançam), gente.
## Paleta: a do jogo + 1 rampa nova só do templo, "ds" (céu do entardecer): ds0 6b3f78, ds1 a8587e, ds2 d86f6e, ds3 f6a35e.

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

# Horas do dia. sk = 8 cores do escuro ao claro; tudo que está longe usa índices dessa lista (perspectiva aérea).
const HOURS := {
	"tarde": {"sk": ["b0", "p0", "ds0", "ds1", "ds2", "ds3", "y1", "y2"], "sun": Vector2(420, 134), "rim": "ds3",
		"lamps": true, "top": 0.55, "hor": 5.0, "stars": true, "fg": 0, "valley": ["d1", "gr0", "d2"],
		"water": ["ds1", "g3", "cream", "white", "y2"]},
	"manha": {"sk": ["ink", "b0", "b1", "st1", "b2", "b3", "white", "y2"], "sun": Vector2(66, 128), "rim": "white",
		"lamps": false, "top": 3.9, "hor": 5.6, "stars": false, "fg": 0, "valley": ["gr0", "gr1", "gr2"],
		"water": ["b2", "b3", "st3", "white", "white"]},
}

var R := ""
var MOCK := ""
var FRAMES_DIR := ""
var L
var MAN := {}
var HR := {}
var SK: Array = []
var SUN := Vector2.ZERO
var HOUR := ""

# camadas da hora atual
var LY := {}

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	R = args[0].replace("\\", "/").trim_suffix("/") + "/"
	var fi := args.find("--frames")
	if fi >= 0 and fi + 1 < args.size():
		FRAMES_DIR = args[fi + 1].replace("\\", "/").trim_suffix("/") + "/"
		DirAccess.make_dir_recursive_absolute(FRAMES_DIR)
	MOCK = R + "docs/arte/mockups/"
	L = load(R + "tools/art/pixel_lib.gd").new()
	L.add_ramp(["p0", "ds0", "ds1", "ds2", "ds3", "y1", "y2"], ["", "6b3f78", "a8587e", "d86f6e", "f6a35e", "", ""])
	var f := FileAccess.open(R + "assets/sprites/manifest.json", FileAccess.READ)
	MAN = JSON.parse_string(f.get_as_text())
	f.close()
	var scenes := {}
	var layers_tarde := {}
	for h in ["tarde", "manha"]:
		set_hour(h)
		build_layers()
		if h == "tarde":
			layers_tarde = LY.duplicate()
		scenes[h] = compose(0, true)
		scenes[h].save_png(MOCK + "fase9c1_templo_%s.png" % h)
		scaled(scenes[h], 2).save_png(MOCK + "fase9c1_templo_%s_x2.png" % h)
		if FRAMES_DIR != "":
			for q in NFR:
				compose(q, true).save_png(FRAMES_DIR + "%s_%03d.png" % [h, q])
		if h == "tarde":
			scenes["vazio"] = compose(0, false)
			scenes["hud"] = compose(0, true)
			hud_strip(scenes["hud"])
			scenes["vazio"].save_png(MOCK + "fase9c1_templo_tarde_vazio.png")
	set_hour("tarde")
	LY = layers_tarde
	make_layers_sheet()
	make_board(scenes)
	print("9c1 templo: amostra gravada em ", MOCK)
	quit()

# ================================================================== util
func set_hour(h: String) -> void:
	HOUR = h
	HR = HOURS[h]
	SK = HR.sk
	SUN = HR.sun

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
	s += 2.3 * exp(-pow(d / 30.0, 2.0)) + 1.2 * exp(-pow(d / 115.0, 2.0))
	return s

func make_sky() -> Image:
	var img: Image = L.blank(W, H)
	for y in H:
		for x in W:
			var s := sky_s(x, y)
			# raios do sol (crepusculares), bem sutis, só acima do sol
			if y < SUN.y - 6:
				var ang := atan2(y - SUN.y, x - SUN.x)
				var ray := 0.5 + 0.5 * sin(ang * 26.0 + 3.0 * vn(ang * 6.0, 95))
				var d := Vector2(x - SUN.x, y - SUN.y).length()
				s += 0.45 * (ray - 0.5) * exp(-d / 260.0) * clampf((SUN.y - y) / 30.0, 0.0, 1.0)
			img.set_pixel(x, y, qc(s, x, y))
	# sol
	var sr := 11.0 if HOUR == "tarde" else 9.0
	for y in range(int(SUN.y - sr - 2), int(SUN.y + sr + 2)):
		for x in range(int(SUN.x - sr - 2), int(SUN.x + sr + 2)):
			var d := Vector2(x + 0.5 - SUN.x, y + 0.5 - SUN.y).length()
			if d <= sr - 1.0:
				P(img, x, y, "y2")
			elif d <= sr:
				P(img, x, y, "y1" if HOUR == "tarde" else "y2")
	# estrelas só no alto escuro do entardecer
	if HR.stars:
		for i in 26:
			var x := int(hsh(i, 1, 71) * W)
			var y := 18 + int(hsh(i, 2, 71) * 40)
			if sky_s(x, y) < 1.4:
				P(img, x, y, "p2" if i % 3 else "white")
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
	var near := exp(-pow((cx - SUN.x) / 80.0, 2.0))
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
			var s := base + span * lum + 1.3 * near * clampf(ny + 0.2, 0.0, 1.0)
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
			var s := 2.9 + 0.3 * (vn2(x * 0.08, y * 0.2, 13) - 0.5) + 0.8 * exp(-pow((x - SUN.x) / 90.0, 2.0))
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
				d = minf(d, 0.45)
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
			var dash := posmod(y - q * 3 + off, 13)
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
		if hsh(y, q % 4, 4) > 0.82:
			P(img, x0 - 1, y, wc[1])
		if hsh(y, q % 4, 5) > 0.82:
			P(img, x0 + w, y, wc[1])
	# nuvem de borrifo no pé da queda (pulsa) se misturando com a névoa
	var pr := 9.0 + (q % 4) * 0.6
	for y in range(FALL_Y1 - 10, FALL_Y1 + 4):
		for x in range(FALL_X - 14, FALL_X + 20):
			var nx := (x - FALL_X - 3.0) / (pr + 3.0)
			var ny := (y - FALL_Y1 + 3.0) / 6.0
			var rr := nx * nx + ny * ny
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

func shadow_casters() -> Array:
	## [x0, x1, comprimento] na linha y 221 (pilares, pés da ruína, poste, parapeito curto)
	var c := [[PIL_L.x, PIL_L.y, 120.0], [PIL_R.x, PIL_R.y, 120.0], [0, 41, 150.0], [119, 145, 150.0],
		[POLE_X, POLE_X + 1, 80.0]]
	c.append([0, GAP_REPAIR.x - 1, 7.0])
	c.append([GAP_REPAIR.y + 1, GAP_STAIRS.x - 1, 7.0])
	c.append([GAP_STAIRS.y + 1, W - 1, 7.0])
	return c

var _casters := []
func in_shadow(x: int, y: int) -> float:
	## 0 = sol, 1 = sombra (com borda de dither no fim da sombra comprida)
	var dirx := -0.85 if SUN.x > 320 else 0.85
	var k := float(y - 221)
	if k < 0:
		return 0.0
	var x0 := x - dirx * k
	var best := 0.0
	if _casters.is_empty():
		_casters = shadow_casters()
	for cs in _casters:
		if x0 >= cs[0] and x0 <= cs[1] + 0.99 and k <= cs[2]:
			var fade := clampf((cs[2] - k) / 18.0, 0.0, 1.0)
			best = maxf(best, fade)
	return best

func make_floor() -> Image:
	var img: Image = L.blank(W, H)
	for y in range(FLOOR_Y, H):
		var ri := row_of(y)
		var stag := 0.5 if ri % 2 else 0.0
		for x in W:
			var u := floor_u(x, y)
			var c := ""
			var deck := absf(u) <= DECK_U and y >= DECK_Y
			if deck:
				var pu := (u / DECK_U + 1.0) * 5.0
				var pl := int(floor(pu))
				var pl_prev := int(floor((floor_u(x - 1, y) / DECK_U + 1.0) * 5.0))
				c = "br3" if hsh(pl, 0, 44) > 0.55 else "br2"
				if vn(y * 0.3 + pl * 13.0, 45) > 0.88:
					c = L.shade(L.col(c), -1).to_html(false)
					c = color_name(Color.html(c))
				if pl != pl_prev:
					c = "br1"
				# tábuas que terminam (juntas de topo, alternadas)
				var jy := [246, 265, 288, 315]
				for j in jy.size():
					if y == jy[j] and (pl + j) % 2 == 0:
						c = "br1"
				# pregos
				if (y == 240 or y == 276 or y == 301) and absf(pu - pl - 0.25) < 0.08:
					c = "br0"
				if y == DECK_Y or absf(absf(u) - DECK_U) < 0.004:
					c = "br0"
			else:
				var cu := u / 0.16 + stag
				var col := int(floor(cu))
				var col_prev := int(floor(floor_u(x - 1, y) / 0.16 + stag))
				var hv := hsh(col, ri, 3)
				c = "g1"
				if hv < 0.2:
					c = "g0"
				elif hv > 0.84:
					c = "g2"
				if hsh(x, y, 4) < 0.03:
					c = "g0" if c != "g0" else "d2"
				var joint: bool = col != col_prev or y == ROWS[ri]
				var side := clampf((absf(u) - 0.45) / 0.6, 0.0, 1.0)
				if joint:
					c = "d2"
					if hsh(x, y, 5) < 0.05 + 0.7 * side:
						c = "gr1" if hsh(x, y, 6) < 0.6 else "gr0"
				elif side > 0.0 and vn2(x * 0.12, y * 0.25, 7) > 0.78 - side * 0.2 and (x + y) % 2 == 0:
					c = "gr1"
				# laje rachada
				if hv > 0.93 and not joint:
					var fx := cu - col
					var fy := float(y - ROWS[ri]) / float(ROWS[mini(ri + 1, ROWS.size() - 1)] - ROWS[ri])
					if absf(fx - 0.3 - fy * 0.4) < 0.04:
						c = "d2"
			var col_c: Color = L.col(c)
			# luz: fundo do terraço mais quente, cantos da frente mais escuros
			var step := 0
			var sh := in_shadow(x, y)
			var shaded := sh > bayer(x, y)
			if deck:
				step = -1 if shaded else 0
			else:
				# pedra pega o sol baixo: clara no fundo, esmaece para a frente
				var lit_k := clampf((318.0 - y) / 60.0, 0.0, 1.0)
				if not shaded and lit_k > bayer(x + 1, y):
					step = 1
					# poça de sol quente no fundo, entre os pilares
					var k2 := float(y - 221)
					var xp := x - (-0.85 if SUN.x > 320 else 0.85) * k2
					if y < 252 and xp > PIL_L.y and xp < PIL_R.x and (252 - y) / 22.0 > bayer(x, y + 2):
						step = 2
				if shaded and y > 300:
					step = -1
			if y > 304 and absf(floor_u(x, y)) > 0.9:
				step -= 1
			if step != 0:
				col_c = L.shade(col_c, step)
			img.set_pixel(x, y, col_c)
	# tatame novo da escola (lona azul com borda crua) na frente à esquerda
	for y in range(296, H):
		for x in W:
			var u := floor_u(x, y)
			if u > -0.66 and u < -0.36:
				var edge := u < -0.645 or u > -0.375 or y < 298
				var c := "cream" if edge else ("b1" if (int((u + 0.66) * 60) % 6) else "b0")
				if in_shadow(x, y) > bayer(x, y):
					c = color_name(L.shade(L.col(c), -1))
				P(img, x, y, c)
	# pedrinhas soltas na frente do remendo do parapeito
	for i in 14:
		var x := GAP_REPAIR.x + int(hsh(i, 1, 9) * 34)
		var y := 222 + int(hsh(i, 2, 9) * 6)
		P(img, x, y, "g2")
		P(img, x, y + 1, "d2")
	return img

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
	# nome riscado na pedra (o velho esteve aqui)
	var cx := 228
	var cy := 203
	var gx := cx
	for i in TXT_CARVE.length():
		var g: Array = MINI[TXT_CARVE[i]]
		var gw: int = (g[0] as String).length()
		for r in 5:
			for k in gw:
				if g[r][k] == "#":
					P(img, gx + k, cy + r, "d1")
		gx += gw + 1
	# risquinho embaixo do nome (sublinhado torto, feito com pressa)
	for x in range(cx - 1, gx):
		if x % 5 != 3:
			P(img, x, cy + 7 + (1 if x > cx + 9 else 0), "d2")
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
		P(img, x, 180, rim if HOUR == "manha" else "g3")
		P(img, x, 181, "d1")
	blend(img, mala(), 9, 163)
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
	var rim: String = "ds3" if HOUR == "tarde" else "gr3"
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
		# marcas de altura riscadas: a do Osmar ("O") e uma bem mais alta ("P", o poste)
		for m in [[162, "O"], [124, "P"]]:
			L.R(img, x0 + 3, m[0], 12, 1, "g3")
			L.R(img, x0 + 3, m[0] + 1, 12, 1, "d2")
			var g: Array = MINI[m[1]]
			for r in 5:
				for k in 3:
					if g[r][k] == "#":
						P(img, x0 + 17 + k, m[0] - 2 + r, "g3")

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
	return img

# ================================================================== peças animadas da frente
func sag_pt(a: Vector2, b: Vector2, sag: float, t: float) -> Vector2:
	var p := a.lerp(b, t)
	p.y += sin(t * PI) * sag
	return p

func make_flags(q: int) -> Image:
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
			var lean := int(round(sin(ph * 1.5 + k * 0.9 + si) * 1.2)) - 1
			# bandeirinha triangular: 5 de largura, 6 de altura, ponta balança com o vento
			for r in 6:
				var hwid := 2.5 * (1.0 - r / 6.0)
				var cxp := p.x + lean * (r / 5.0)
				for xx in range(int(round(cxp - hwid)), int(round(cxp + hwid))):
					var cc := c
					if r >= 4 or xx == int(round(cxp - hwid)):
						cc = color_name(L.shade(L.col(c), -1))
					P(img, xx, int(p.y) + 1 + r, cc)
	# bandeira da escola no poste (rabo de andorinha), ondulando para a esquerda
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
	for y in fh:   # rabo de andorinha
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

func make_lamps(q: int, base: Image) -> void:
	## lampiões pendurados na viga; à tarde acesos, com halo que tremula (pinta no quadro já montado)
	for i in LAMPS.size():
		var lx: int = LAMPS[i]
		var ly := 46
		if HR.lamps:
			var rr := 15.0 + (1.0 if hsh(q / 2, i, 70) > 0.5 else 0.0)
			for y in range(int(ly - rr), int(ly + rr) + 1):
				for x in range(int(lx - rr), int(lx + rr) + 1):
					var d := Vector2(x - lx, (y - ly) * 1.1).length()
					if d < rr and (rr - d) / rr * 1.4 > bayer(x, y):
						shade_px(base, x, y, 1)
		for y in range(BEAM_Y + 9, ly - 6):
			P(base, lx, y, "d1")
		var lp: Image = L.blank(7, 12)
		L.R(lp, 1, 0, 5, 2, "st0")
		P(lp, 3, 0, "st1")
		L.R(lp, 0, 2, 7, 7, "st0")
		var on: bool = HR.lamps
		L.R(lp, 1, 3, 5, 5, ("y1" if on else "st2"))
		if on:
			L.R(lp, 2, 4, 3, 3, "y2" if (q + i) % 5 else "y1")
		else:
			P(lp, 2, 4, "white")
		L.R(lp, 3, 2, 1, 7, "st0")
		L.R(lp, 1, 9, 5, 2, "y0")
		L.R(lp, 1, 10, 5, 1, "br2")
		L.R(lp, 2, 11, 3, 1, "br1")
		L.stamp(base, lp, lx - 3, ly - 6)

func cement_sack() -> Image:
	## o saco de batata cheio de cimento (história do Osmar), pendurado no arco
	var s: Image = L.blank(19, 32)
	for y in range(5, 32):
		var t := (y - 5) / 26.0
		var hwid := 5.0 + 4.5 * sin(minf(t * 1.6, 1.0) * PI * 0.5)
		if y > 27:
			hwid -= (y - 27) * 1.2
		for x in range(int(round(9.5 - hwid)), int(round(9.5 + hwid))):
			var c := "cream"
			if (x + y) % 2 == 0 and hsh(x, y, 80) > 0.4:
				c = "g3"
			if x < 9.5 - hwid + 3:
				c = "g3" if (x + y) % 2 else "g2"
			if x > 9.5 + hwid - 2:
				c = HR.rim if x > 9.5 + hwid - 1.5 else "cream"
			if y > 27:
				c = "g2"
			P(s, x, y, c)
	# boca franzida e amarrada
	L.R(s, 7, 0, 5, 5, "g3")
	L.R(s, 8, 0, 3, 1, "cream")
	L.R(s, 6, 4, 7, 2, "br2")
	P(s, 6, 4, "br3")
	P(s, 12, 5, "br1")
	# listra vermelha desbotada (saco de batata) e o carimbo da batata
	for x in 19:
		for y in [13, 14]:
			if s.get_pixel(x, y).a > 0.0 and (x + y) % 3 != 0:
				P(s, x, y, "r1")
	L.ellipse(s, 9.5, 20.5, 3.0, 2.0, "br2")
	P(s, 8, 20, "br1")
	P(s, 10, 21, "br1")
	# rasgos mostrando o cimento duro
	for p in [[4, 17], [5, 18], [5, 19], [4, 20], [13, 24], [14, 24], [13, 25], [12, 26]]:
		P(s, p[0], p[1], "g1")
	P(s, 5, 17, "g2")
	P(s, 14, 25, "g2")
	# crosta de cimento escorrida no fundo
	L.R(s, 6, 30, 7, 2, "g1")
	P(s, 9, 31, "g0")
	return L.outlined(s)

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

# ================================================================== montagem
func build_layers() -> void:
	LY = {}
	LY.sky = make_sky()
	LY.cirrus = make_cirrus()
	var far := make_far()
	LY.far1 = far[0]
	LY.far2 = far[1]
	LY.sea_body = make_sea_body()
	LY.sea_back = billow_rows(0, 4)
	LY.mid = make_mid()
	LY.valley = make_valley()
	LY.sea_front = billow_rows(4, 8)
	LY.terrace = make_terrace()
	LY.sack = cement_sack()
	LY.bag = temple_bag()

func compose(q: int, with_people: bool) -> Image:
	var im: Image = LY.sky.duplicate()
	# cirros: 1 px a cada 8 quadros
	var sh := q / 8
	blend(im, LY.cirrus, sh, 0)
	blend(im, LY.cirrus, sh - W, 0)
	blend(im, LY.far1, 0, 0)
	blend(im, LY.far2, 0, 0)
	blend(im, LY.sea_back, 0, 0)
	blend(im, LY.sea_body, 0, 0)
	blend(im, LY.mid, 0, 0)
	blend(im, make_fall(q), 0, 0)
	blend(im, LY.valley, 0, 0)
	blend(im, LY.sea_front, 0, 0)
	blend(im, make_mist(q), 0, 0)
	blend(im, make_birds(q), 0, 0)
	blend(im, LY.terrace, 0, 0)
	# saco de cimento no arco (balança 1 px)
	var sx: int = [0, 0, 1, 1, 0, 0, -1, -1][(q / 3) % 8]
	for y in range(104, 113):
		P(im, int(ARCH_C.x) + (sx if y > 108 else 0), y, "br3" if y % 2 else "cream")
	L.R(im, int(ARCH_C.x) - 1, 102, 3, 2, "st1")
	blend(im, LY.sack, int(ARCH_C.x) - 10 + sx, 111)
	make_lamps(q, im)
	blend(im, make_flags(q), 0, 0)
	# saco do templo pendurado na viga
	var bx: int = [0, 0, 1, 0, 0, -1][(q / 4) % 6]
	for y in range(BEAM_Y + 10, P_BAG.y + 1):
		var t := float(y - BEAM_Y - 10) / float(P_BAG.y - BEAM_Y - 10)
		var x := P_BAG.x + int(round(bx * t))
		P(im, x - 1, y, "cream" if y % 3 else "br3")
		P(im, x, y, "br3" if y % 3 else "cream")
		P(im, x - 2, y, "ink")
		P(im, x + 1, y, "ink")
	var items := []
	items.append([LY.bag, Vector2i(P_BAG.x - 16 + bx, P_BAG.y - 1), 253])
	if with_people:
		items.append_array(people(q))
	items.sort_custom(func(a, b): return a[2] < b[2])
	var fs := frame_of("floor_shadow")
	for it in items:
		if it[2] != 253:
			var px: Vector2i = it[1] + GPIV
			blend(im, fs, px.x - 16, px.y - 5)
	for it in items:
		blend(im, it[0], it[1].x, it[1].y)
	return im

func hud_strip(im: Image) -> void:
	## HUD aproximado (o de verdade é do UI/UX)
	L.R(im, 0, 0, 640, 18, "d1")
	L.text(im, "TREINO 9,2T  +31,5B/S   $ 4,1B", 6, 5, "gr3", 1)
	L.text_right(im, "TEMPLO NA MONTANHA: TREINO X?", 634, 5, "y1", 1)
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
	var BH := 2150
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
	label(b, "ACIMA: MANHÃ. ABAIXO: TARDE SEM HUD.", 16, y3 + 362, "g3")
	# 4) objetos das histórias do Osmar, zoom 4x
	var y4 := y3 + 380
	label(b, "4. OBJETOS DAS HISTÓRIAS DO OSMAR (ZOOM 4X, RECORTADOS DA CENA). HOVER DE 1 LINHA = RASCUNHO, O ROTEIRISTA FECHA.", 16, y4, "y1")
	var tarde: Image = scenes["tarde"]
	var objs := [
		[Rect2i(64, 98, 34, 50), "SACO DE BATATA COM CIMENTO", "\"NO MEU TEMPO ERA CIMENTO", "NUM SACO DE BATATA.\""],
		[Rect2i(2, 146, 38, 38), "MALA COM 3 ADESIVOS", "\"TODO MUNDO CAI PRIMEIRO.", "EU CAÍ EM TRÊS PAÍSES.\""],
		[Rect2i(222, 198, 30, 16), "NOME RISCADO NO PARAPEITO", "\"OSMAR\": ELE ESTEVE AQUI", "(PUXA A FOTO ANTIGA DELE)"],
		[Rect2i(456, 114, 38, 56), "MARCAS DE ALTURA NO PILAR", "\"EU APANHEI DE UM POSTE.\"", "O DO OSMAR E UMA BEM MAIS ALTA"],
	]
	var ox := 16
	for o in objs:
		var r: Rect2i = o[0]
		var z := 4 if r.size.y <= 60 else 2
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
	var y5 := y4 + 300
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
