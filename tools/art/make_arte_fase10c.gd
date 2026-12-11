extends SceneTree
## Fase 10c (Diretor de Arte): ARTE FINAL (placeholder gerado por código) da arena e do momento do CAPITÃO NAUFRÁGIO, cena A
## aprovada pelo dono, "A AVENIDA VIRA RIO" (docs/fases/fase10c-conceito.md §2.3/§2.4; amostra em docs/arte/mockups/fase10c_cenas.png).
## Sai do modo mockup: grava os PNGs em assets/sprites/chave_mundial/ com os ids arena_naufragio_* e o registro em
## tools/art/fase10c_pecas.json (o manifest NÃO é mexido aqui; quem registra é o UI/UX). Tudo original, só a paleta de 45
## (pixel_lib.gd), sem alfa parcial (luz = andar na rampa com dither), sem modulate.
## A cena B (de frente para a proa) saiu deste arquivo: está no commit afd6e189 e na prancha fase10c_cenas.png.
## Grava (todos em chave_mundial/):
##   A1 arena parada .. arena_naufragio_bg, _crowd_back (2q), _crowd_front (2q), _ropes_side, _semaforo (recorte, 3q)
##   A2 o momento ..... arena_naufragio_rio_sobe (8 quadros 640x360 no lugar do _bg)
##   A3 navegando ..... arena_naufragio_nav_ceu, _nav_cidade (laço 640), _nav_fachadas (laço 1280), _nav_agua (laço 1280, 4q),
##                      _nav_viaduto, _nav_navio (2q: mastros em pé / abaixados), _nav_crowd_back (2q), _nav_crowd_front (2q)
##   vitória .......... arena_naufragio_vitoria_bg
##   docs/arte/mockups/fase10c_pecas.png (prancha de conferência)
## O Naufrágio na prancha é SILHUETA DE MARCAÇÃO (o de verdade é do Artista de Personagens). O lutador é o sprite do jogo.
## Rodar headless de uma pasta temporária com project.godot vazio (não importa o projeto):
##   godot --headless --path <tmp_vazio> --script <repo>/tools/art/make_arte_fase10c.gd -- <repo> [--no-assets]

const VPY := -28.0
const CANVAS_TOP := 262
const CANVAS_BOT := 342
const XL_B := 104
const XR_B := 536
const POST_H := 66
const ROPE_F := [0.30, 0.61, 0.92]
const SKIRT_BOT := 357
const CROWD_Y := 180
const FRONT_Y := 312
const ROPES_Y := 196
const ROPES_H := 161
const SP := "assets/sprites/"
const CM := "chave_mundial/"
## a avenida em perspectiva (A1/A2): horizonte, altura do olho, escala lateral
const N_HOR := 150.0
const N_CAM := 72.0
const N_KX := 230.0
## o navio: corrimão da amurada de lá, começo da parte fechada (abaixo do corrimão), linha do convés
const RAIL := 206
const BULW := 12
const N_DECK := 240
const N_MOON := Vector2(430, 80)
const NAV_MOON := Vector2(508, 76)
const VIT_MOON := Vector2(560, 70)
const N_MAST := [50, 592]
const HINGE := 100
const LAMPS := [216, 320, 424]
const CLEATS := [214, 426]
const AM_Z := 1.8
## navegando
const LOOP_W := 1280
const LOOP_BASE := 198
const LOOP_TOP := 50
const CITY_W := 640
const CITY_TOP := 64
const WATER_Y0 := 198
const WATER_Y1 := 230
const VIAD_W := 280
const VIAD_Y0 := 46
const VIAD_Y1 := 232

var R := ""
var OUT := ""
var MOCK := ""
var NO_ASSETS := false
var L
var CHECKS: Array = []
var META := {}
var F := {}
var SCN := {}
var PLAYER: Image
var LOOP_IMG: Image
var LOOP_DRY: Image
var CITY_IMG: Image
var ROPES_RAW: Image
var ROPES_LAYER: Image

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	R = args[0].replace("\\", "/").trim_suffix("/") + "/"
	NO_ASSETS = args.has("--no-assets")
	OUT = R + SP
	MOCK = R + "docs/arte/mockups/"
	L = load(R + "tools/art/pixel_lib.gd").new()
	PLAYER = load_png(R + SP + "fight/fight_player_idle_disc.png").get_region(Rect2i(0, 0, 112, 104))
	make_a1()
	make_a2()
	make_a3()
	make_vitoria()
	paleta_check()
	if not NO_ASSETS:
		var f := FileAccess.open(R + "tools/art/fase10c_pecas.json", FileAccess.WRITE)
		f.store_string(JSON.stringify(META, "\t", true))
		f.close()
	prancha()
	for c in CHECKS:
		print(c)
	print("10c: ", META.size(), " peças", " (não gravadas)" if NO_ASSETS else "")
	quit()

# ================================================================== util
func strip(frames: Array) -> Image:
	var fw: int = frames[0].get_width()
	var fh: int = frames[0].get_height()
	var s: Image = L.blank(fw * frames.size(), fh)
	for i in frames.size():
		s.blit_rect(frames[i], Rect2i(0, 0, fw, fh), Vector2i(i * fw, 0))
	return s

func save_sheet(id: String, rel: String, frames: Array, fps: float, extra: Dictionary) -> void:
	F[id] = frames
	var m := {"rel": rel, "frame_size": [frames[0].get_width(), frames[0].get_height()], "frames": frames.size(),
		"fps": fps, "pivot": [0, 0]}
	for k in extra:
		m[k] = extra[k]
	META[id] = m
	if NO_ASSETS:
		return
	var path := OUT + rel
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	strip(frames).save_png(path)

func paleta_check() -> void:
	var ok := {}
	for k in L.PAL_HEX:
		if not (k as String).begins_with("f"):
			ok[(L.C[k] as Color).to_html(false)] = true
	var bad := 0
	for id in F:
		for im in F[id]:
			for y in (im as Image).get_height():
				for x in (im as Image).get_width():
					var c: Color = im.get_pixel(x, y)
					if c.a > 0.0 and (c.a < 1.0 or not ok.has(c.to_html(false))):
						bad += 1
	CHECKS.append("paleta: %d px fora da paleta de 45 ou com alfa parcial (todas as peças)" % bad)

func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)

func P(im: Image, x: int, y: int, c) -> void:
	L.P(im, x, y, c)

func pmap(img: Image, x: int, y: int, rows: Array, leg: Dictionary) -> void:
	for j in rows.size():
		var r: String = rows[j]
		for i in r.length():
			var ch := r[i]
			if ch != "." and leg.has(ch):
				L.P(img, x + i, y + j, leg[ch])

func bayer(x: int, y: int) -> float:
	return (L.BAYER[posmod(y, 4)][posmod(x, 4)] + 0.5) / 16.0

func hsh(x: int, y: int, s: int) -> float:
	var h := (x * 73856093) ^ (y * 19349663) ^ (s * 83492791)
	return float(absi(h) % 1000) / 1000.0

func rampc(names: Array, lv: float, x: int, y: int) -> String:
	lv = clampf(lv, 0.0, names.size() - 1.001)
	var i := int(lv)
	return names[i + 1] if bayer(x, y) < lv - i else names[i]

func load_png(p: String) -> Image:
	var im := Image.load_from_file(p)
	im.convert(Image.FORMAT_RGBA8)
	return im

func blit(dst: Image, src: Image, x: int, y: int) -> void:
	dst.blend_rect(src, Rect2i(Vector2i.ZERO, src.get_size()), Vector2i(x, y))

func scaled(src: Image, k: int) -> Image:
	var s: Image = src.duplicate()
	s.resize(src.get_width() * k, src.get_height() * k, Image.INTERPOLATE_NEAREST)
	return s

func half(src: Image) -> Image:
	var s: Image = src.duplicate()
	s.resize(src.get_width() / 2, src.get_height() / 2, Image.INTERPOLATE_NEAREST)
	return s

func shd(im: Image, x: int, y: int, n: int) -> void:
	if x < 0 or y < 46 or x >= im.get_width() or y >= im.get_height():
		return
	var c := im.get_pixel(x, y)
	if c.a > 0.0:
		im.set_pixel(x, y, L.shade(c, n))

func kf(y: float) -> float:
	return (y - VPY) / (CANVAS_BOT - VPY)

func x_at(xb: float, y: float) -> float:
	return 320.0 + (xb - 320.0) * kf(y)

func cap(img: Image, a: Vector2, b: Vector2, r: float, c) -> void:
	var n := int(a.distance_to(b)) + 1
	for i in n + 1:
		var p := a.lerp(b, float(i) / n)
		L.ellipse(img, p.x, p.y, r, r, c)

func curve(img: Image, pts: Array, c, mask := Callable()) -> void:
	for i in pts.size() - 1:
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[i + 1]
		var n := int(maxf(absf(b.x - a.x), absf(b.y - a.y))) + 1
		for k in n + 1:
			var p := a.lerp(b, float(k) / n)
			var xi := int(round(p.x))
			var yi := int(round(p.y))
			if mask.is_valid() and not mask.call(xi, yi):
				continue
			P(img, xi, yi, c)

func sag_pts(a: Vector2, b: Vector2, sag: float, n := 24) -> Array:
	var out := []
	for i in n + 1:
		var t := float(i) / n
		out.append(a.lerp(b, t) + Vector2(0, sag * 4.0 * t * (1.0 - t)))
	return out

func rope(img: Image, a: Vector2, b: Vector2, sag: float, c := "br1", hi := "") -> void:
	var pts := sag_pts(a, b, sag, int(a.distance_to(b) / 6.0) + 4)
	curve(img, pts, c)
	if hi != "":
		var h := []
		for p in pts:
			h.append(p + V(0, -1))
		curve(img, h, hi, func(x, y): return hsh(x, y, 3) < 0.45)

func outline_layer(src: Image) -> Image:
	var out: Image = src.duplicate()
	for y in src.get_height():
		for x in src.get_width():
			if src.get_pixel(x, y).a > 0.0:
				continue
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var q: Vector2i = Vector2i(x, y) + d
				if q.x >= 0 and q.y >= 0 and q.x < src.get_width() and q.y < src.get_height() and src.get_pixel(q.x, q.y).a > 0.0:
					P(out, x, y, "ink")
					break
	return out

func vol_shade(src: Image) -> void:
	var ref: Image = src.duplicate()
	for y in src.get_height():
		for x in src.get_width():
			var c := ref.get_pixel(x, y)
			if c.a == 0.0 or c == L.C.ink:
				continue
			var up: bool = y == 0 or ref.get_pixel(x, y - 1).a == 0.0
			var lf := x == 0 or ref.get_pixel(x - 1, y).a == 0.0
			var dn := y == src.get_height() - 1 or ref.get_pixel(x, y + 1).a == 0.0
			var rt := x == src.get_width() - 1 or ref.get_pixel(x + 1, y).a == 0.0
			if up or (lf and bayer(x, y) < 0.6):
				src.set_pixel(x, y, L.shade(c, 1))
			elif dn or rt:
				src.set_pixel(x, y, L.shade(c, -1))

func glow(img: Image, c: Vector2, r0: float, r1: float, k: float, ysq := 1.0, mask := Callable()) -> void:
	## halo: sobe 1 degrau na rampa com pontilhado (2 degraus perto do centro)
	for y in range(maxi(46, int(c.y - r1 / ysq)), mini(img.get_height(), int(c.y + r1 / ysq) + 1)):
		for x in range(maxi(0, int(c.x - r1)), mini(img.get_width(), int(c.x + r1) + 1)):
			var d := Vector2(x - c.x, (y - c.y) * ysq).length()
			if d < r0 or d > r1:
				continue
			if mask.is_valid() and not mask.call(x, y):
				continue
			var t := 1.0 - (d - r0) / (r1 - r0)
			if bayer(x, y) < k * t:
				shd(img, x, y, 2 if t > 0.75 and bayer(x, y) < 0.5 else 1)

func dark(img: Image, c: Vector2, r0: float, r1: float, k: float, ysq := 1.0) -> void:
	## vinheta: desce 1 degrau fora do raio
	for y in range(46, img.get_height()):
		for x in img.get_width():
			var d := Vector2(x - c.x, (y - c.y) * ysq).length()
			if d < r0:
				continue
			var t := clampf((d - r0) / (r1 - r0), 0.0, 1.0)
			if bayer(x, y) < k * t:
				shd(img, x, y, -1)

func vignette(img: Image) -> void:
	dark(img, V(320, 250), 280.0, 430.0, 0.6, 1.3)

## luz quente (sódio, lampião): troca os frios por quentes no facho e sobe 1 no miolo
const WARM := {"ink": "br0", "d1": "br0", "d2": "br1", "g0": "br1", "g1": "br2", "g2": "br3", "g3": "y0",
	"b0": "br0", "b1": "br1", "b2": "br2", "b3": "y0", "st0": "br1", "st1": "br2", "st2": "br3", "st3": "y0",
	"gr0": "br0", "gr1": "br1", "p0": "r0", "p1": "r1", "cream": "y1", "white": "y2"}

func warm(img: Image, c: Vector2, r0: float, r1: float, k: float, ysq := 1.0, up := true, mask := Callable()) -> void:
	for y in range(maxi(46, int(c.y - r1 / ysq)), mini(img.get_height(), int(c.y + r1 / ysq) + 1)):
		for x in range(maxi(0, int(c.x - r1)), mini(img.get_width(), int(c.x + r1) + 1)):
			var d := Vector2(x - c.x, (y - c.y) * ysq).length()
			if d > r1:
				continue
			if mask.is_valid() and not mask.call(x, y):
				continue
			var t := 1.0 if d < r0 else 1.0 - (d - r0) / (r1 - r0)
			if bayer(x, y) < k * t:
				var col: Color = img.get_pixel(x, y)
				if col.a == 0.0:
					continue
				for key in WARM:
					if col == L.C[key]:
						P(img, x, y, WARM[key])
						break
				if up and t > 0.6 and bayer(x + 1, y + 2) < k * (t - 0.6) * 2.0:
					shd(img, x, y, 1)

func stars(img: Image, seed_: int, y0: int, y1: int, n: int, avoid: Vector2, ar: float) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	for i in n:
		var x := rng.randi_range(0, img.get_width() - 1)
		var y := rng.randi_range(y0, y1)
		if Vector2(x, y).distance_to(avoid) < ar:
			continue
		P(img, x, y, "white" if i % 9 == 0 else ("g3" if i % 3 == 0 else "g1"))
		if i % 23 == 0:
			for d in [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]:
				P(img, x + d.x, y + d.y, "g1")

func moon(img: Image, c: Vector2, r := 11.0) -> void:
	## a lua de verdade: disco frio, luz de cima/esquerda, mares pontilhados, sem contorno
	var mares := [[V(-3, -2), 3.2], [V(4, 3), 2.6], [V(1, -6), 1.8], [V(-5, 5), 1.8], [V(5, -3), 1.4]]
	for y in range(int(c.y - r - 1), int(c.y + r + 2)):
		for x in range(int(c.x - r - 1), int(c.x + r + 2)):
			var v := Vector2(x + 0.5 - c.x, y + 0.5 - c.y)
			var d := v.length()
			if d > r:
				continue
			var lv := 2.3 - (v.x + v.y) / r * 0.6 - (d / r) * 0.5
			for m in mares:
				var mv: Vector2 = v - (m[0] as Vector2) * (r / 11.0)
				if mv.length() < (m[1] as float) * (r / 11.0):
					lv -= 0.8
			var col := rampc(["g2", "g3", "cream", "white"], lv, x, y)
			if d > r - 1.0 and v.x + v.y > 2.0:
				col = "g2"
			P(img, x, y, col)

func hud(img: Image) -> void:
	L.R(img, 0, 0, img.get_width(), 46, "ink")

func diff_box(ims: Array) -> Rect2i:
	var a: Image = ims[0]
	var x0 := 99999
	var y0 := 99999
	var x1 := -1
	var y1 := -1
	for k in range(1, ims.size()):
		var b: Image = ims[k]
		for y in a.get_height():
			for x in a.get_width():
				if a.get_pixel(x, y) != b.get_pixel(x, y):
					x0 = mini(x0, x)
					y0 = mini(y0, y)
					x1 = maxi(x1, x)
					y1 = maxi(y1, y)
	return Rect2i(x0, y0, x1 - x0 + 1, y1 - y0 + 1)

func rot_pt(p: Vector2, deg: float, pivot := Vector2(320, 300)) -> Vector2:
	var a := deg_to_rad(deg)
	var c := cos(a)
	var s := sin(a)
	var d := p - pivot
	return pivot + Vector2(c * d.x - s * d.y, s * d.x + c * d.y)

func rotate_img(src: Image, deg: float, pivot := Vector2(320, 300)) -> Image:
	var out: Image = src.duplicate()
	var ang := deg_to_rad(deg)
	var c := cos(ang)
	var s := sin(ang)
	for y in range(46, 360):
		for x in 640:
			var v := Vector2(x, y) - pivot
			var sx := clampi(int(round(pivot.x + v.x * c + v.y * s)), 0, 639)
			var sy := clampi(int(round(pivot.y - v.x * s + v.y * c)), 46, 359)
			out.set_pixel(x, y, src.get_pixel(sx, sy))
	return out

# ------------------------------------------------------------------ gente
func person(img: Image, x: int, feet: int, h: int, body: String, rim: String, arm: int, hat := -1, stripe := "", phone := false) -> void:
	## figura de costas ou de longe, sem rosto. arm: 0 baixo, 1 acenando, 2 apontando. stripe = listra do pijama.
	## phone = filmando com o celular (a tela acesa na mão erguida)
	if phone:
		arm = 1
	h = maxi(h, 8)
	var top := feet - h
	var hr := maxi(2, h / 8)
	var cy := top + hr
	L.ellipse(img, x + 0.5, cy + 0.5, hr + 1.0, hr + 1.0, "ink")
	L.ellipse(img, x + 0.5, cy + 0.5, hr, hr, ["br0", "sk0", "d1", "br1"][posmod(x * 7 + feet, 4)])
	if hat >= 0:
		L.R(img, x - hr - 1, cy - hr - 1, hr * 2 + 3, 2, "ink")
		L.R(img, x - hr, cy - hr - 1, hr * 2 + 1, 1, ["b1", "gr1", "r1", "br2", "cream"][hat % 5])
	var sw := hr * 2 + 3
	L.R(img, x - sw / 2 - 1, cy + hr, sw + 2, feet - cy - hr, "ink")
	L.R(img, x - sw / 2, cy + hr + 1, sw, feet - cy - hr - 1, body)
	if stripe != "":
		for yy in range(cy + hr + 2, feet - 1, 2):
			L.R(img, x - sw / 2, yy, sw, 1, stripe)
	L.R(img, x + sw / 2 - 1, cy + hr + 1, 1, maxi(1, (feet - cy - hr) / 2), rim)
	P(img, x + hr - 1, cy - hr + 1, rim)
	if h > 12:
		L.R(img, x - 1, feet - maxi(2, h / 5), 2, maxi(2, h / 5), "ink")
	if arm == 1:
		L.line(img, x + sw / 2, cy + hr + 1, x + sw / 2 + 2, cy - hr - 2, "ink")
		L.line(img, x + sw / 2 + 1, cy + hr + 1, x + sw / 2 + 3, cy - hr - 2, body)
	elif arm == 2:
		L.line(img, x - sw / 2, cy + hr + 1, x - sw / 2 - 4, cy - 1, "ink")
		L.line(img, x - sw / 2 - 1, cy + hr + 1, x - sw / 2 - 5, cy - 1, body)
	if phone:
		P(img, x + sw / 2 + 3, cy - hr - 3, "white")
		P(img, x + sw / 2 + 3, cy - hr - 2, "b3")
		P(img, x + sw / 2 + 4, cy - hr - 3, "b3")

func person_w(img: Image, x: int, feet: int, h: int, body: String, rim: String, arm: int, hat: int, stripe: String, phone: bool, clip_y: int) -> void:
	## a mesma figura com a água pela canela: nada abaixo de clip_y, e a marola em volta
	if clip_y >= feet:
		person(img, x, feet, h, body, rim, arm, hat, stripe, phone)
		return
	var t: Image = L.blank(48, h + 16)
	var fl := h + 10
	person(t, 24, fl, h, body, rim, arm, hat, stripe, phone)
	for yy in t.get_height():
		var sy := yy + feet - fl
		if sy >= clip_y:
			continue
		for xx in t.get_width():
			var c := t.get_pixel(xx, yy)
			if c.a > 0.0 and x - 24 + xx >= 0 and x - 24 + xx < img.get_width() and sy >= 0 and sy < img.get_height():
				img.set_pixel(x - 24 + xx, sy, c)
	var hr := maxi(2, h / 8)
	for xx in range(x - hr - 3, x + hr + 4):
		if posmod(xx, 2) == 0:
			P(img, xx, clip_y, "b3")
	P(img, x - hr - 4, clip_y + 1, "b2")
	P(img, x + hr + 4, clip_y + 1, "b2")

func head_in_window(img: Image, x: int, y: int, c: String) -> void:
	## cabeça e ombros contra a janela acesa
	L.R(img, x - 2, y + 3, 5, 3, c)
	L.R(img, x - 1, y, 3, 3, c)

# ================================================================== a AVENIDA em perspectiva (A1 e A2)
## O navio encalhou atravessado na Avenida do Rio (o rio canalizado corre por baixo). O ringue está no convés, entre os 2
## mastros; as cordas são cabos do navio presos nos cabeços e no cabrestante. Câmera no convés, de lado: por cima da
## amurada vemos a avenida até o horizonte (o navio está atravessado, então o costado olha para a avenida).
func n_gy(z: float) -> float:
	return N_HOR + N_CAM / z

func n_x(X: float, z: float) -> float:
	return 320.0 + X * N_KX / z

func n_y(h: float, z: float) -> float:
	return N_HOR + (N_CAM - h) / z

func n_sky(img: Image, moon_c: Vector2, y1: int, dawn := false) -> void:
	L.R(img, 0, 0, img.get_width(), img.get_height(), "ink")
	for y in range(46, y1):
		for x in img.get_width():
			var t := float(y - 46) / float(y1 - 46)
			var c := rampc(["ink", "d1", "b0", "b1"], t * 2.3 + 0.1, x, y)
			if dawn and t > 0.6:
				# madrugada: o roxo do dia nascendo atrás dos prédios
				c = rampc(["b0", "b1", "p0", "p1"], (t - 0.6) / 0.4 * 2.4 + 0.5, x, y)
			P(img, x, y, c)
	stars(img, 1101, 48, y1 - 40, 120 if dawn else 240, moon_c, 40.0)
	glow(img, moon_c, 14.0, 120.0, 0.6, 1.1)
	moon(img, moon_c, 16.0)

## prédios de cada lado: [z0, z1, altura, rampa, estilo]. Estilos: res (sacadas), deco (pilastras e coroamento), vidro
## (torre envidraçada), sobrado (janelas de veneziana, floreira, beiral de telha), com (comercial, janelas em fita)
const SEG_L := [
	[0.8, 1.42, 96.0, ["br1", "br2", "br3"], "sobrado"],
	[1.42, 2.0, 210.0, ["d1", "d2", "g0"], "res"],
	[2.0, 2.65, 150.0, ["gr0", "gr1", "gr2"], "com"],
	[2.65, 3.8, 300.0, ["b0", "b1", "b2"], "vidro"],
	[3.8, 5.4, 190.0, ["br0", "br1", "br2"], "deco"],
	[5.4, 8.5, 240.0, ["d1", "d2", "g0"], "res"],
	[8.5, 60.0, 210.0, ["ink", "d1", "b0"], "far"]]
const SEG_R := [
	[0.8, 1.55, 124.0, ["st0", "st1", "st2"], "com"],
	[1.55, 2.3, 250.0, ["br0", "br1", "br2"], "deco"],
	[2.3, 2.85, 84.0, ["r0", "r1", "r2"], "sobrado"],
	[2.85, 4.2, 210.0, ["d1", "d2", "g0"], "res"],
	[4.2, 6.6, 310.0, ["b0", "b1", "b2"], "vidro"],
	[6.6, 60.0, 200.0, ["ink", "d1", "b0"], "far"]]
const FH := {"res": 22.0, "deco": 26.0, "vidro": 11.0, "sobrado": 24.0, "com": 20.0}
const WF := {"res": 3.2, "deco": 4.6, "vidro": 7.0, "sobrado": 2.6, "com": 5.0}

func win_c(col: int, fl: int, sd: int, top_part: bool, mid: bool, low: bool) -> String:
	var r := hsh(col, fl, sd)
	if r < 0.4:
		if r < 0.13 and low and mid:
			return "d1"
		return "y1" if top_part else "y0"
	if r < 0.47:
		return "b2"
	if r < 0.52:
		return "r1"
	return "d1" if r < 0.88 else "b1"

func shop_px(ramp: Array, h: float, z: float, x: int, y: int, sd: int, ground: float) -> String:
	if h < 1.5:
		return ramp[0]
	var sq := z * 1.6
	var r := hsh(int(sq), sd, 9)
	if h > ground - 2.5:
		return ramp[2]
	if fposmod(sq, 1.0) < 0.06:
		return ramp[0]
	if r < 0.4:
		if h > ground - 9.0:
			var st := fposmod(z * 14.0, 1.0) < 0.5
			if r < 0.2:
				return "r2" if st else "cream"
			return "gr1" if st else "cream"
		return rampc(["y0", "y1"], 1.2 - h / 30.0, x, y)
	if r < 0.8:
		return "st1" if posmod(y, 2) == 0 else "st0"
	var u := fposmod(sq, 1.0)
	if u > 0.4 and u < 0.6 and h < ground - 8.0:
		return "y1"
	return ramp[1]

func wall_px(sty: String, ramp: Array, H: float, h: float, z: float, x: int, y: int, sd: int) -> String:
	var c := rampc(ramp, 1.1 + 0.5 / z, x, y)
	if sty == "far":
		if fposmod(h, 9.0) < 3.0 and fposmod(z * 6.0, 1.0) < 0.4 and hsh(int(z * 6.0), int(h / 9.0), sd) < 0.25:
			return "y0"
		return c
	var ground := 34.0 if sty == "com" else 26.0
	if h < ground:
		return shop_px(ramp, h, z, x, y, sd, ground)
	if h > H - 5.0:
		match sty:
			"sobrado":
				return "r1" if h > H - 2.5 else ("r0" if bayer(x, y) < 0.5 else "ink")
			"vidro":
				return "b2" if h > H - 2.0 else "ink"
			"deco":
				return ramp[2] if fposmod(h, 2.0) < 1.0 else ramp[0]
		return ramp[2] if h > H - 2.0 else c
	var fh_: float = FH[sty]
	var hh := h - ground
	var fl := int(hh / fh_)
	var fr := fposmod(hh, fh_) / fh_
	var wq: float = z * float(WF[sty])
	var wc := fposmod(wq, 1.0)
	var col := int(wq)
	match sty:
		"res":
			var bal := (col + fl) % 2 == 0 and fl > 0
			if bal and fr < 0.08:
				return "g1"
			if bal and fr < 0.22 and wc > 0.22 and wc < 0.8 and posmod(x, 2) == 0:
				return "ink"
			if fr > 0.3 and fr < 0.82 and wc > 0.3 and wc < 0.72:
				return win_c(col, fl, sd, fr > 0.72, absf(wc - 0.5) < 0.12, fr < 0.6)
		"deco":
			if wc < 0.12:
				return ramp[2]
			if wc < 0.17:
				return ramp[0]
			if fr > 0.18 and fr < 0.86 and wc > 0.38 and wc < 0.66:
				return win_c(col, fl, sd, fr > 0.76, true, fr < 0.5)
			if fr < 0.14 and posmod(x + y, 3) == 0:
				return ramp[0]
		"vidro":
			if wc < 0.12 or fr < 0.14:
				return "d1"
			var r := hsh(col, fl, sd)
			if r < 0.2:
				return "y0" if fr < 0.7 else "y1"
			if fposmod(wq * 0.18 + hh * 0.012, 1.0) < 0.1:
				return "b3"
			return "b1" if r < 0.7 else "b2"
		"sobrado":
			var inw := fr > 0.25 and fr < 0.8
			if inw and wc > 0.32 and wc < 0.68:
				return win_c(col, fl, sd, fr > 0.7, true, fr < 0.55)
			if inw and ((wc > 0.22 and wc <= 0.32) or (wc >= 0.68 and wc < 0.78)):
				return "gr1" if posmod(y, 2) == 0 else "gr0"
			if fr > 0.18 and fr <= 0.25 and wc > 0.24 and wc < 0.76:
				return "r2" if hsh(x, y, 4) < 0.3 else "gr2"
		"com":
			if fr < 0.1:
				return ramp[2]
			if fr > 0.35 and fr < 0.78 and wc > 0.1:
				var r2 := hsh(col, fl, sd)
				if r2 < 0.35:
					return "y0" if fr < 0.7 else "y1"
				return "d1" if r2 < 0.85 else "b1"
	if fr < 0.04:
		return ramp[0]
	return c

func n_facades(img: Image) -> void:
	for side in [-1, 1]:
		var segs: Array = SEG_L if side < 0 else SEG_R
		for x in 640:
			if (x - 320) * side <= 2:
				continue
			var z := 1.3 * N_KX / absf(x - 320.0)
			var si := -1
			for i in segs.size():
				if z >= segs[i][0] and z < segs[i][1]:
					si = i
			if si < 0:
				continue
			var s: Array = segs[si]
			var H: float = s[2]
			var ramp: Array = s[3]
			var yt := int(n_y(H, z))
			var yb := int(n_gy(z))
			var edge := absf(z - float(s[0])) < 0.012 * z or absf(z - float(s[1])) < 0.012 * z
			for y in range(maxi(46, yt), yb + 1):
				var c := "ink"
				if not edge:
					if y == yt:
						c = ramp[2]
					elif y > yt + 1:
						c = wall_px(s[4], ramp, H, N_CAM - (y - N_HOR) * z, z, x, y, si * 7 + side + 20)
				P(img, x, y, c)

func tank_persp(img: Image, side: int, z: float, H: float) -> void:
	## caixa-d'água de fibra em cima da laje, nas pernas de ferro (atrás da platibanda)
	var x := n_x(side * 1.42, z)
	var base := n_y(H, z)
	var w := maxf(4.0, 20.0 / z)
	var hh := maxf(3.0, 12.0 / z)
	var lg := maxf(2.0, 7.0 / z)
	for k in [-0.4, 0.4]:
		L.R(img, int(x + k * w), int(base - lg), 1, int(lg) + 1, "ink")
	L.R(img, int(x - w / 2) - 1, int(base - lg - hh) - 1, int(w) + 2, int(hh) + 2, "ink")
	for yy in range(int(base - lg - hh), int(base - lg)):
		for xx in range(int(x - w / 2), int(x + w / 2)):
			P(img, xx, yy, rampc(["d1", "st0", "st1"], 1.7 - (xx - (x - w / 2)) / w * 1.2, xx, yy))
	L.R(img, int(x - w / 2), int(base - lg - hh), int(w), 1, "st2")

func antenna(img: Image, side: int, z: float, H: float) -> void:
	var x := int(n_x(side * 1.38, z))
	var base := int(n_y(H, z))
	var hh := maxi(4, int(18.0 / z))
	L.R(img, x, base - hh, 1, hh, "ink")
	for k in 3:
		var w := maxi(2, int((7 - k * 2) / z * 1.6))
		L.R(img, x - w / 2, base - hh + 1 + k * maxi(1, int(3.0 / z)), w, 1, "ink")

func billboard_persp(img: Image, z0: float, z1: float, H: float) -> void:
	## o outdoor do café em cima do sobrado da direita, de frente para a avenida (em perspectiva): xícara, fumaça e um
	## pão francês, sem letra nenhuma. 2 refletores em cima, pernas até a laje
	var xa := int(n_x(1.34, z1))
	var xb := int(n_x(1.34, z0))
	for x in range(xa, xb + 1):
		var z := 1.34 * N_KX / (x - 320.0)
		var u := (z - z0) / (z1 - z0)
		var yt := n_y(H + 34.0, z)
		var yb := n_y(H + 10.0, z)
		for y in range(int(yt), int(yb) + 1):
			var v := (y - yt) / maxf(1.0, yb - yt)
			var c := rampc(["y0", "y1", "y2"], 1.4 - v * 0.8, x, y)
			# a xícara (marrom), o pires e a fumaça
			if u > 0.18 and u < 0.48 and v > 0.42 and v < 0.84:
				c = "br1" if u < 0.24 else "br2"
				if v > 0.42 and v < 0.5:
					c = "br0"
			if u > 0.46 and u < 0.54 and v > 0.5 and v < 0.7 and absf(v - 0.6) > 0.05:
				c = "br1"
			if v > 0.84 and v < 0.92 and u > 0.12 and u < 0.56:
				c = "cream"
			if v > 0.1 and v < 0.4 and absf(u - 0.33 - sin(v * 18.0) * 0.04) < 0.025:
				c = "white"
			# o pão francês
			var pv := Vector2((u - 0.74) / 0.16, (v - 0.62) / 0.16)
			if pv.length() < 1.0:
				c = "br3" if pv.y < 0.0 else "br2"
				if absf(pv.x + pv.y * 0.3) < 0.12 or absf(pv.x - 0.5 + pv.y * 0.3) < 0.1:
					c = "y1"
			if y <= int(yt) + 0 or y >= int(yb) or x <= xa or x >= xb:
				c = "ink"
			P(img, x, y, c)
		if absf(u - 0.2) < 0.03 or absf(u - 0.8) < 0.03:
			for y in range(int(yb), int(n_y(H, z)) + 1):
				P(img, x, y, "ink")
	for u in [0.3, 0.7]:
		var z := lerpf(z0, z1, u)
		var x := int(n_x(1.34, z))
		var yt := int(n_y(H + 34.0, z))
		L.R(img, x - 2, yt - 4, 5, 2, "ink")
		L.R(img, x - 1, yt - 4, 3, 1, "y2")

func neon_cross(img: Image, side: int, z: float) -> void:
	## a cruz verde da farmácia, saindo da fachada (de frente para a câmera), acesa
	var cx := int(n_x(side * 1.2, z))
	var cy := int(n_y(40.0, z))
	var s := maxi(2, int(4.0 / z * 1.6))
	L.R(img, int(n_x(side * 1.3, z)), cy, cx - int(n_x(side * 1.3, z)), 1, "ink")
	for r in [[cx - s * 3 / 2 - 1, cy - s / 2 - 1, s * 3 + 2, s + 2], [cx - s / 2 - 1, cy - s * 3 / 2 - 1, s + 2, s * 3 + 2]]:
		L.R(img, r[0], r[1], r[2], r[3], "ink")
	L.R(img, cx - s * 3 / 2, cy - s / 2, s * 3, s, "gr3")
	L.R(img, cx - s / 2, cy - s * 3 / 2, s, s * 3, "gr3")
	P(img, cx, cy, "y2")
	glow(img, V(cx, cy), 3.0, 16.0, 0.8)

func n_roof_props(img: Image) -> void:
	for t in [[-1, 1.72, 210.0], [1, 3.4, 210.0], [-1, 4.5, 190.0], [1, 2.05, 250.0]]:
		tank_persp(img, t[0], t[1], t[2])
	for a in [[-1, 1.52, 210.0], [1, 1.9, 250.0], [-1, 3.1, 300.0], [1, 5.0, 310.0], [-1, 1.9, 210.0]]:
		antenna(img, a[0], a[1], a[2])
	billboard_persp(img, 2.36, 2.8, 84.0)
	neon_cross(img, -1, 2.3)

func n_far_city(img: Image) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1201
	var x := 190
	while x < 450:
		var w := rng.randi_range(8, 18)
		var hgt := rng.randi_range(8, 34)
		L.R(img, x, int(N_HOR) - hgt, w, hgt, "d1")
		L.R(img, x, int(N_HOR) - hgt, w, 1, "b0")
		for wy in range(int(N_HOR) - hgt + 2, int(N_HOR) - 1, 3):
			for wx in range(x + 1, x + w - 1, 3):
				if rng.randf() < 0.2:
					P(img, wx, wy, "y0")
		x += w + rng.randi_range(0, 3)
	# a caixa-d'água do bairro nas pernas de ferro
	for lx in [354, 366]:
		L.line(img, lx, int(N_HOR) - 2, lx + (2 if lx < 360 else -2), 104, "d2")
	L.line(img, 355, 130, 365, 118, "d2")
	L.R(img, 348, 92, 26, 13, "ink")
	for yy in range(93, 104):
		for xx in range(349, 373):
			P(img, xx, yy, rampc(["d1", "st0", "st1"], 1.6 - (xx - 349) * 0.05, xx, yy))
	P(img, 360, 88, "r2")

func covered(X: float, z: float, wl: float) -> bool:
	## a água sobe das sarjetas para o meio da pista (com poças), e acima de 1 cobre a calçada
	if wl <= 0.0:
		return false
	var ax := absf(X)
	if ax >= 1.0:
		return wl > 1.02 + hsh(int(X * 40.0), int(z * 20.0), 7) * 0.12
	var need := (1.0 - ax) * 0.92 + (hsh(int(X * 26.0), int(z * 12.0), 11) - 0.5) * 0.22
	return wl > need

func n_ground(img: Image) -> void:
	for y in range(int(N_HOR) + 1, 360):
		var z := N_CAM / (y - N_HOR)
		for x in 640:
			var X := (x - 320.0) * z / N_KX
			var ax := absf(X)
			if ax > 1.3:
				continue
			var c := ""
			if ax >= 1.0:
				c = rampc(["d1", "d2", "g0"], 1.2 + (0.3 if fposmod(z * 4.0, 1.0) < 0.08 else 0.0), x, y)
				if ax < 1.035:
					c = "g1"
			else:
				c = rampc(["ink", "d1", "d2"], 1.0 + (hsh(x / 2, y, 41) - 0.5) * 0.6, x, y)
				var px1 := 0.6 / (N_KX / z)
				if absf(X) < 0.012 + px1 and fposmod(z * 2.0, 1.0) < 0.5:
					c = "y0"
				if absf(ax - 0.5) < 0.01 + px1 and fposmod(z * 2.0 + 0.3, 1.0) < 0.45:
					c = "g2"
				if z > 1.0 and z < 1.28 and fposmod(X * 7.0, 1.0) < 0.5 and ax < 0.95:
					c = "g3"
				# o sulco: 2 riscos fundos e retos vindos do horizonte até a quilha
				for sx in [0.14, 0.30]:
					var dd := absf(X - sx) * N_KX / z
					if dd < 1.0 + 1.0 / z:
						c = "ink"
					elif dd < 2.0 + 1.0 / z:
						c = "g1"
			P(img, x, y, c)
	# bueiros na sarjeta, em fileira até o horizonte
	var z := 1.12
	while z < 14.0:
		for sg in [-1.0, 1.0]:
			var bx := n_x(sg * 0.985, z)
			var by := n_gy(z)
			var w := maxi(1, int(10.0 / z))
			L.R(img, int(bx) - w / 2, int(by) - 1, w, 2, "ink")
			if w > 3:
				for k in range(0, w, 2):
					P(img, int(bx) - w / 2 + k, int(by) - 1, "g0")
		z *= 1.18

func n_water(img: Image, wl: float) -> void:
	## a avenida virou rio. Espelho de verdade: cada coluna reflete em volta da linha de base da fachada dela (o prédio de
	## perto reflete mais baixo), com marola, o caminho da lua e espuma na borda da água
	var ref: Image = img.duplicate()
	for y in range(int(N_HOR) + 1, 360):
		var z := N_CAM / (y - N_HOR)
		for x in 640:
			var X := (x - 320.0) * z / N_KX
			if absf(X) >= 1.3 or not covered(X, z, wl):
				continue
			var zf := 1.3 * N_KX / maxf(absf(x - 320.0), 1.0)
			var base := n_gy(maxf(zf, 0.8))
			var wob := int(round(sin(y * 0.9 + x * 0.05) * (0.5 + 2.0 / z)))
			var sy := clampi(int(2.0 * base - y) + int(round(sin(x * 0.3 + y) * 1.0)), 46, 359)
			var c: Color = ref.get_pixel(clampi(x + wob, 0, 639), sy)
			c = L.shade(c, -1)
			if c == L.C["ink"] or c == L.C["d1"]:
				c = L.C["b1"] if bayer(x, y) < 0.2 else (L.C["b0"] if bayer(x, y) < 0.75 else L.C["d1"])
			var dm := absf(x - N_MOON.x) / (5.0 + (y - N_HOR) * 0.32)
			if dm < 1.0 and posmod(y + int(x * 0.2), 3) != 0 and bayer(x, y) < 1.0 - dm:
				c = L.C["cream"] if bayer(x + 1, y) < (1.0 - dm) * 0.6 else L.C["b3"]
			elif posmod(y, 4) == 0 and hsh(x / 6, y, 3) < 0.18:
				c = L.shade(c, 1)
			if not covered(X, z, wl - 0.06) and bayer(x, y) < 0.55:
				c = L.C["b3"] if bayer(x, y + 1) < 0.4 else L.C["white"]
			img.set_pixel(x, y, c)

func n_spouts(img: Image, s: float, lids: bool) -> void:
	## todos os bueiros cospem água ao mesmo tempo, em fileira até o horizonte (s = força)
	var z := 1.12
	while z < 14.0:
		for sg in [-1.0, 1.0]:
			var bx := n_x(sg * 0.985, z)
			var by := n_gy(z)
			var hgt := 34.0 / z * s
			var reach := 0.22 * N_KX / z * (0.4 + 0.6 * s)
			var n := int(reach) + 3
			for i in n:
				var t := float(i) / n
				var px: float = bx - sg * reach * t
				var py := by - hgt * 4.0 * t * (1.0 - t)
				var r := maxf(0.6, 2.4 / z) * (1.0 + t) * (0.6 + 0.4 * s)
				L.ellipse(img, px, py, r, r, "b3" if t < 0.6 else "white")
				if r > 1.6:
					P(img, int(px + sg * r * 0.5), int(py + r * 0.5), "b2")
				if t > 0.3:
					for k in 3:
						P(img, int(px + (hsh(i, k, int(z * 10)) - 0.5) * 8.0 / z), int(py + hsh(k, i, 3) * 6.0 / z), "white")
			L.ellipse_dither(img, bx - sg * 2.0 / z, by - 1, 5.0 / z + 1, 2.0 / z + 1, "white")
			if lids and z < 4.0:
				var lx: float = bx - sg * 3.0 / z
				var ly := by - hgt * 1.5 - 5.0 / z
				L.ellipse(img, lx, ly, maxf(1.5, 4.5 / z), maxf(1.0, 1.6 / z), "ink")
				L.ellipse(img, lx, ly - 0.5, maxf(0.8, 3.5 / z), maxf(0.5, 1.0 / z), "g0")
		z *= 1.18

func n_lamps(img: Image, wl: float) -> void:
	for z in [1.25, 1.8, 2.6, 3.8, 5.5, 8.0, 12.0]:
		for sg in [-1.0, 1.0]:
			var x := int(n_x(sg * 1.12, z))
			var yb := int(n_gy(z))
			var yt := int(n_y(70.0, z))
			L.R(img, x, yt, maxi(1, int(3.0 / z)), yb - yt, "ink")
			var ax := int(n_x(sg * 0.95, z))
			L.line(img, x, yt, ax, yt - int(2.0 / z), "ink")
			var lw := maxi(2, int(7.0 / z))
			L.R(img, ax - lw / 2, yt - int(2.0 / z), lw, maxi(1, int(3.0 / z)), "y1")
			if wl > 1.0:
				for k in range(int(3.0 / z) + 1):
					P(img, x - 1 + k * 2, yb, "b3")
				# o reflexo da lâmpada na água
				for k in range(1, int(22.0 / z)):
					if k % 2 == 0 or k < 3:
						P(img, ax, int(n_gy(z * 0.97)) + k, "y0" if k < int(9.0 / z) + 1 else "br2")
			warm(img, V(ax, yt + 4.0 / z), 3.0 / z, 70.0 / z, 0.7, 0.7)

func n_trees(img: Image, wl: float) -> void:
	## árvores da calçada (oiti), troncos no meio-fio, copa escura pega a luz do poste por cima
	for t in [[-1.2, 2.2], [-1.2, 3.3], [1.2, 3.1], [1.2, 4.6], [-1.2, 5.8]]:
		var z: float = t[1]
		var x := n_x(t[0], z)
		var yb := n_gy(z)
		var yk := n_y(18.0, z)
		var tw := maxi(1, int(3.0 / z))
		L.R(img, int(x) - tw / 2 - 1, int(yk), tw + 2, int(yb - yk), "ink")
		L.R(img, int(x) - tw / 2, int(yk), tw, int(yb - yk), "br0")
		var c := V(x, n_y(30.0, z))
		var rx := 13.0 / z
		var ry := 10.0 / z
		for y in range(int(c.y - ry - 2), int(c.y + ry + 2)):
			for xx in range(int(c.x - rx - 2), int(c.x + rx + 2)):
				var v := Vector2((xx - c.x) / rx, (y - c.y) / ry)
				var d := v.length() + (hsh(xx / 2, y / 2, 33) - 0.5) * 0.35
				if d > 1.0:
					continue
				var col := rampc(["ink", "gr0", "gr1", "gr2"], 1.6 - v.y * 0.8 - d * 0.5, xx, y)
				if d > 0.9:
					col = "ink"
				P(img, xx, y, col)
		if wl > 1.0:
			P(img, int(x) - tw, int(yb), "b3")
			P(img, int(x) + tw, int(yb), "b3")

func n_semaforo(img: Image, st: String) -> void:
	## o semáforo perto, na calçada da esquerda, com o braço sobre a avenida (pisca amarelo de madrugada; fica VERDE no momento)
	var z := 1.08
	var px := int(n_x(-1.1, z))
	var py := int(n_gy(z))
	var top := int(n_y(84.0, z))
	L.R(img, px - 1, top, 3, py - top, "ink")
	L.R(img, px, top, 1, py - top, "g0")
	var ax := int(n_x(-0.7, z))
	L.R(img, px, top, ax - px + 2, 3, "ink")
	L.R(img, px + 1, top + 1, ax - px, 1, "g0")
	L.R(img, ax - 4, top + 2, 9, 22, "ink")
	L.R(img, ax - 3, top + 3, 7, 20, "d2")
	L.R(img, ax - 3, top + 3, 1, 20, "g0")
	for i in 3:
		var on := (i == 1 and st == "amarelo") or (i == 2 and st == "verde")
		var c: String = ["r0", "br1", "gr0"][i]
		if on:
			c = ["r3", "y1", "gr3"][i]
		L.R(img, ax - 3, top + 3 + i * 6, 7, 1, "ink")
		L.ellipse(img, ax + 0.5, top + 6.5 + i * 6, 2.0, 2.0, c)
		if on:
			P(img, ax - 1, top + 5 + i * 6, "y2")
	if st != "apagado":
		glow(img, V(ax, top + 6 + (6 if st == "amarelo" else 12)), 2.0, 18.0, 0.8)

func n_props(img: Image, p: Dictionary) -> void:
	var wl: float = p.get("wl", 0.0)
	n_semaforo(img, p.get("sem", "amarelo"))
	# o pórtico com a placa ZONA PORTUÁRIA 38 KM
	var z := 1.6
	var x0 := int(n_x(-0.56, z))
	var x1 := int(n_x(0.56, z))
	var y0 := int(n_y(82.0, z))
	var y1 := int(n_y(60.0, z))
	for sx in [-1.04, 1.04]:
		var gx := int(n_x(sx, z))
		L.R(img, gx - 1, y0 + 2, 3, int(n_gy(z)) - y0 - 2, "ink")
		L.R(img, gx, y0 + 2, 1, int(n_gy(z)) - y0 - 2, "g1")
	L.R(img, int(n_x(-1.04, z)), y0 + 4, int(n_x(1.04, z)) - int(n_x(-1.04, z)), 2, "ink")
	L.R(img, x0 - 1, y0 - 1, x1 - x0 + 2, y1 - y0 + 2, "ink")
	L.R(img, x0, y0, x1 - x0, y1 - y0, "gr1")
	L.R(img, x0 + 1, y0 + 1, x1 - x0 - 2, 1, "white")
	L.R(img, x0 + 1, y1 - 2, x1 - x0 - 2, 1, "white")
	L.text_center(img, "ZONA PORTUÁRIA 38 KM", (x0 + x1) / 2, y0 + 3, "white", 1)
	# o ônibus parado com o motorista olhando
	z = 2.3
	var bx0 := int(n_x(-0.72, z))
	var bx1 := int(n_x(-0.3, z))
	var by1 := int(n_gy(z))
	var by0 := int(n_y(48.0, z))
	L.R(img, bx0 - 1, by0 - 1, bx1 - bx0 + 2, by1 - by0 + 1, "ink")
	L.R(img, bx0, by0, bx1 - bx0, by1 - by0 - 2, "gr1")
	L.R(img, bx0 + 2, by0 + 4, bx1 - bx0 - 4, 9, "ink")
	L.R(img, bx0 + 3, by0 + 5, bx1 - bx0 - 6, 7, "b2")
	L.R(img, bx0 + 3, by0 + 5, bx1 - bx0 - 6, 1, "b3")
	head_in_window(img, bx0 + 9, by0 + 7, "d1")
	head_in_window(img, bx0 + 20, by0 + 8, "d1")
	L.R(img, bx0 + 3, by0 + 1, bx1 - bx0 - 6, 2, "y0")
	for hx in [bx0 + 2, bx1 - 4]:
		L.R(img, hx, by1 - 8, 2, 2, "y2")
		glow(img, V(hx + 1, by1 - 7), 1.0, 9.0, 0.8, 1.6)
	if wl > 0.5:
		var wy := by1 - int(minf(wl, 1.25) * 6.0)
		for yy in range(wy, by1 + 1):
			for xx in range(bx0 - 3, bx1 + 4):
				var c := "b1" if bayer(xx, yy) < 0.5 else "b0"
				if yy == wy:
					c = "b3" if posmod(xx, 3) != 0 else "white"
				P(img, xx, yy, c)
	# cones tombados ao lado do sulco (com água, boiando deitados)
	for cz in [1.5, 2.4, 3.6]:
		var cx := int(n_x(0.42, cz))
		var cy := int(n_gy(cz))
		var s := maxi(2, int(6.0 / cz))
		if wl < 0.45:
			L.trap(img, cy - s, cy, cx, cx, cx - s - 2, cx + 1, "ink")
			L.trap(img, cy - s + 1, cy - 1, cx, cx, cx - s, cx, "r2")
			P(img, cx - s / 2, cy - s / 2, "white")
		else:
			L.R(img, cx - s - 1, cy - 2, s + 3, 3, "ink")
			L.R(img, cx - s, cy - 1, s + 1, 1, "r2")
			P(img, cx - s / 2, cy - 1, "white")
			P(img, cx - s - 2, cy, "b3")
			P(img, cx + 2, cy, "b3")

## a vizinhança nas calçadas: de longe (fundo fixo) e de perto (camada do público, 2 quadros)
const PPL_FAR := [[-1.15, 2.1, 1], [-1.2, 2.5, 0], [-1.12, 3.1, 2], [-1.18, 3.6, 0], [1.15, 2.0, 0], [1.1, 2.7, 2], [1.2, 3.4, 1], [1.14, 4.2, 0]]
const PPL_NEAR := [
	[-1.14, 1.16, 0, "b1", "", false, -1], [-1.24, 1.26, 1, "p1", "p2", false, -1], [-1.12, 1.42, 2, "cream", "", false, 3],
	[-1.22, 1.58, 0, "r1", "r2", false, -1], [-1.15, 1.74, 1, "gr1", "", true, -1],
	[1.13, 1.14, 1, "br2", "", true, -1], [1.23, 1.24, 0, "b2", "b3", false, 4], [1.12, 1.4, 2, "r2", "", false, -1],
	[1.2, 1.56, 0, "d2", "", false, 1], [1.16, 1.72, 1, "y0", "", false, -1]]

func n_people_far(img: Image, wl: float) -> void:
	for p in PPL_FAR:
		var z: float = p[1]
		var h := maxi(4, int(17.0 / z))
		var feet := int(n_gy(z))
		var clip := feet - maxi(1, int(4.0 / z)) if wl > 1.02 else 999
		person_w(img, int(n_x(p[0], z)), feet, h, ["b1", "r1", "gr1", "p1", "cream"][int(z * 10) % 5], "y0", p[2], -1, "", false, clip)

func street_people(img: Image, f: int, wl: float) -> void:
	for p in PPL_NEAR:
		var z: float = p[1]
		var h := int(17.0 / z)
		var feet := int(n_gy(z))
		var arm: int = p[2]
		if f == 1:
			arm = [1, 0, 2][arm]
			if int(z * 100) % 2 == 0:
				feet -= 1
		var clip := feet - int(5.0 / z) if wl > 1.02 else 999
		person_w(img, int(n_x(p[0], z)), feet, h, p[3], "y0", arm, p[6], p[4], p[5], clip)

func n_street(p: Dictionary) -> Image:
	var img: Image = L.blank(640, 360)
	var wl: float = p.get("wl", 0.0)
	n_sky(img, N_MOON, int(N_HOR) + 2)
	n_far_city(img)
	n_facades(img)
	n_roof_props(img)
	n_ground(img)
	if wl > 0.0:
		n_water(img, wl)
	n_lamps(img, wl)
	n_trees(img, wl)
	n_props(img, p)
	n_people_far(img, wl)
	if p.get("ppl", false):
		street_people(img, 0, wl)
	var s: float = p.get("s", 0.0)
	if s > 0.0:
		n_spouts(img, s, p.get("lids", false))
	return img

# ------------------------------------------------------------------ as amarras (do poste da calçada ao cunho da amurada)
func amarra_pts(side: int) -> Array:
	return [V(n_x(side * 1.12, AM_Z), n_y(30.0, AM_Z)), V(CLEATS[0 if side < 0 else 1], RAIL - 1)]

func amarra(img: Image, side: int, st: int, post: Vector2) -> void:
	## st 0 inteira, 1 arrebentada (as pontas caídas), 2 estourando (o estalo)
	var cl: Vector2 = amarra_pts(side)[1]
	L.R(img, int(post.x) - 2, int(post.y) - 1, 5, 4, "ink")
	L.R(img, int(post.x) - 1, int(post.y), 3, 2, "br2")
	if st == 0:
		rope(img, post + V(0, 1), cl + V(0, 1), 5.0, "ink")
		rope(img, post, cl, 5.0, "br2", "br3")
	elif st == 1:
		curve(img, sag_pts(post, post + V(-side * 2, 16), 2.0, 8), "br2")
		curve(img, sag_pts(post + V(1, 0), post + V(-side * 2 + 1, 16), 2.0, 8), "ink")
		curve(img, sag_pts(cl, cl + V(side * 8, 7), 3.0, 8), "br2")
		curve(img, sag_pts(cl + V(0, 1), cl + V(side * 8, 8), 3.0, 8), "ink")
	else:
		var m := post.lerp(cl, 0.45)
		var d := (cl - post).normalized()
		curve(img, [post, m - d * 2.0], "br3")
		curve(img, [post + V(0, 1), m - d * 2.0 + V(0, 1)], "ink")
		curve(img, [m + d * 2.0, cl], "br3")
		curve(img, [m + d * 2.0 + V(0, 1), cl + V(0, 1)], "ink")
		for k in 8:
			var a := k * TAU / 8.0 + 0.3
			var ln := 4.0 + (k % 2) * 3.0
			curve(img, [m + V(cos(a), sin(a)) * 2.0, m + V(cos(a), sin(a)) * ln], "white" if k % 2 == 0 else "y2")
		P(img, int(m.x), int(m.y), "y2")

# ================================================================== o NAVIO de lado (camada própria) e o ringue no convés
func n_rail_top(x: int) -> int:
	var t := RAIL
	if x > 500:
		t -= int(pow(x - 500, 2) * 0.0011)
	if x < 70:
		t -= 10
	return t

func cable_y(x: float, sag: float) -> float:
	var a := float(N_MAST[0] + 7)
	var b := float(N_MAST[1] - 7)
	var t := clampf((x - a) / (b - a), 0.0, 1.0)
	return HINGE + 4.0 + sag * 4.0 * t * (1.0 - t)

func n_ship(st: Dictionary) -> Image:
	## st: wet (convés molhado), spray (respingo por cima da amurada), down (mastaréus abaixados para o viaduto),
	## draped (a vela de ré caiu e está pendurada no cabo dos lampiões: a vitória)
	var img: Image = L.blank(640, 360)
	var wet: bool = st.get("wet", false)
	var spray: bool = st.get("spray", false)
	var down: bool = st.get("down", false)
	var draped: bool = st.get("draped", false)
	# convés: tábuas no sentido do comprimento (horizontais), juntas em perspectiva
	for y in range(N_DECK, 360):
		var lg := log(y - VPY) * 30.0
		var seam := fposmod(lg, 1.0) < 0.14
		var row := int(lg)
		for x in 640:
			var xb := 320.0 + (x - 320.0) / kf(y)
			var lv := 1.5 + (hsh(row, int(xb / 90.0), 71) - 0.5) * 0.7 + (y - N_DECK) * 0.004
			var c := rampc(["ink", "br0", "br1", "br2"], lv, x, y)
			if seam:
				c = "br0" if y < 280 else "ink"
			elif fposmod(xb + row * 37.0, 90.0) < 1.2:
				c = "br0"
			if wet and hsh(int(xb / 11.0), int(lg / 2.0), 72) < 0.16 and not seam:
				c = "b1" if bayer(x, y) < 0.7 else "br0"
				if hsh(int(xb / 3.0), y, 73) < 0.08:
					c = "b2"
			P(img, x, y, c)
	# amurada de lá: parte fechada de tábuas, balaustrada aberta em cima, corrimão
	for x in 640:
		var top := n_rail_top(x)
		var bw := top + BULW
		for y in range(bw, N_DECK):
			var t := float(y - bw) / float(N_DECK - bw)
			var c := rampc(["ink", "br0", "br1"], 1.7 - t * 1.1, x, y)
			if posmod(y - bw, 5) == 4:
				c = "br0"
			if posmod(x, 64) < 4 and y > bw + 2:
				c = rampc(["br1", "br2"], 0.8, x, y)
			P(img, x, y, c)
		P(img, x, bw, "br2")
		P(img, x, bw - 1, "ink")
		var bx := posmod(x, 9)
		if bx < 3:
			for y in range(top + 3, bw - 1):
				P(img, x, y, ["br2", "br1", "ink"][bx])
		P(img, x, top - 1, "ink")
		P(img, x, top, "y0" if x > 300 else "br3")
		P(img, x, top + 1, "br1")
		P(img, x, top + 2, "ink")
		if posmod(x, 48) < 6 and posmod(x, 48) > 1:
			P(img, x, N_DECK - 2, "ink")
			P(img, x, N_DECK - 1, "ink")
	# o degrau do tombadilho (popa, à esquerda)
	L.R(img, 69, n_rail_top(60) - 1, 2, 12, "ink")
	# os cunhos onde as amarras estavam presas
	for cx in CLEATS:
		L.R(img, cx - 4, RAIL - 3, 9, 2, "ink")
		L.R(img, cx - 3, RAIL - 3, 7, 1, "st2")
		L.R(img, cx - 1, RAIL - 2, 3, 2, "ink")
	# o timão perto da amurada
	var wc := V(104, 192)
	L.R(img, 101, 198, 7, 42, "ink")
	L.R(img, 102, 198, 5, 42, "br1")
	L.R(img, 102, 198, 1, 42, "br2")
	for k in 8:
		var a := k * TAU / 8.0 + 0.2
		curve(img, [wc, wc + V(cos(a), sin(a)) * 17.0], "ink")
		curve(img, [wc + V(0, -1), wc + V(cos(a), sin(a)) * 17.0 + V(0, -1)], "br2")
		L.R(img, int(wc.x + cos(a) * 17.0) - 1, int(wc.y + sin(a) * 17.0) - 1, 3, 3, "ink")
		P(img, int(wc.x + cos(a) * 17.0), int(wc.y + sin(a) * 17.0), "br3")
	L.ring(img, wc.x, wc.y, 13.0, 13.0, 2.6, "ink")
	L.ring(img, wc.x, wc.y, 12.5, 12.5, 1.2, "br2")
	L.ellipse(img, wc.x, wc.y, 3.0, 3.0, "ink")
	L.ellipse(img, wc.x, wc.y, 2.0, 2.0, "y0")
	# o cabrestante atrás do ringue (as cordas de trás dão volta nele)
	var cx0 := 320
	L.R(img, cx0 - 14, 234, 28, 20, "ink")
	for yy in range(235, 253):
		for xx in range(cx0 - 13, cx0 + 13):
			P(img, xx, yy, rampc(["br0", "br1", "br2", "br3"], 2.2 - absf(xx - cx0 + 4) * 0.15, xx, yy))
	L.R(img, cx0 - 16, 233, 32, 3, "br0")
	L.R(img, cx0 - 16, 233, 32, 1, "br3")
	for k in 4:
		L.R(img, cx0 - 30 + k * 18, 230, 6, 2, "br1")
	L.R(img, cx0 - 34, 231, 68, 1, "br2")
	for yy in range(238, 252, 3):
		L.R(img, cx0 - 13, yy, 26, 1, "br3")
	# a corrente da âncora: do cabrestante para o escovém da proa
	for k in 44:
		var p := V(334, 246).lerp(V(626, n_rail_top(626) + 8), k / 43.0) + V(0, sin(k / 43.0 * PI) * 8.0)
		L.ellipse(img, p.x, p.y, 1.5, 1.0, "st1" if k % 2 else "st0")
		if k % 2:
			P(img, int(p.x), int(p.y) - 1, "st2")
	# mastros
	for mi in 2:
		mast(img, mi, down, draped and mi == 0)
	# o cabo entre os 2 mastros (na altura do cesto) e os 3 lampiões do ringue
	var sag := 22.0 if draped else 14.0
	var pts := []
	for k in 41:
		var x := lerpf(N_MAST[0] + 7, N_MAST[1] - 7, k / 40.0)
		pts.append(V(x, cable_y(x, sag)))
	curve(img, pts, "ink")
	for lx in LAMPS:
		var sy := cable_y(lx, sag)
		curve(img, [V(lx, sy), V(lx, 126)], "ink")
		lampiao(img, lx, 126)
	# cabos de reforço: do mastro até o topo dos postes da frente do ringue (fora do chão livre)
	curve(img, [V(N_MAST[0] + 7, 190), V(XL_B, CANVAS_BOT - POST_H - 2)], "br1")
	curve(img, [V(N_MAST[1] - 7, 190), V(XR_B, CANVAS_BOT - POST_H - 2)], "br1")
	# carga no convés (fora do ringue)
	barril(img, 92, 268)
	rolo(img, 128, 256)
	caixote(img, 566, 268)
	barril(img, 612, 300)
	if draped:
		sail_draped(img)
	if spray:
		var rng := RandomNumberGenerator.new()
		rng.seed = 8
		for i in 170:
			var x := rng.randi_range(0, 639)
			var y := n_rail_top(x) - rng.randi_range(1, 14)
			P(img, x, y, "white" if i % 3 == 0 else "b3")
			if i % 5 == 0:
				P(img, x, y - 1, "b3")
	return img

func mast(img: Image, mi: int, down: bool, bare: bool) -> void:
	## mastro real (do pé ao cesto), o cesto (gávea), o mastaréu de cima (em pé ou dobrado para a popa na dobradiça do
	## cesto, para passar debaixo do viaduto), vergas braceadas com a vela enrolada, enxárcias até a amurada de lá
	var mx: int = N_MAST[mi]
	var foot := 304
	for yy in range(HINGE, foot):
		var w := 6
		L.R(img, mx - w - 1, yy, w * 2 + 2, 1, "ink")
		L.R(img, mx - w, yy, w * 2, 1, "br1")
		P(img, mx - w, yy, "br3")
		P(img, mx - w + 1, yy, "br2")
		P(img, mx + w - 1, yy, "br0")
		if posmod(yy, 34) == 0:
			L.R(img, mx - w - 1, yy, w * 2 + 2, 2, "st1")
	# malagueteiro no pé
	L.R(img, mx - 18, foot - 18, 36, 3, "ink")
	L.R(img, mx - 17, foot - 18, 34, 1, "br3")
	for k in 6:
		L.R(img, mx - 15 + k * 6, foot - 23, 2, 6, "br2")
		P(img, mx - 15 + k * 6, foot - 23, "y0")
	for k in [-16, 15]:
		L.R(img, mx + k, foot - 15, 2, 15, "br0")
	L.ellipse(img, mx + 0.5, foot + 1.5, 20.0, 3.0, "ink")
	# enxárcias do mastro real: do cesto até a amurada, com os enfrechates
	for sg in [-1, 1]:
		var ft := []
		var tp := []
		for k in 3:
			var fx: int = mx + sg * (16 + k * 9)
			ft.append(V(fx, n_rail_top(clampi(fx, 0, 639)) - 1))
			tp.append(V(mx + sg * (6 + k * 3), HINGE + 3))
		for k in 3:
			curve(img, [tp[k], ft[k]], "br0")
		for t in range(2, 24):
			var tt := float(t) / 24.0
			curve(img, [(tp[0] as Vector2).lerp(ft[0], tt), (tp[2] as Vector2).lerp(ft[2], tt)], "br0")
	# verga de baixo (vela enrolada, ou nua com os rizes soltos quando a vela caiu)
	yard(img, mx, 138, 56, not bare, V(mx, HINGE + 3))
	# o mastaréu
	if not down:
		for yy in range(46, HINGE):
			L.R(img, mx - 5, yy, 10, 1, "ink")
			L.R(img, mx - 4, yy, 8, 1, "br1")
			P(img, mx - 4, yy, "br3")
			P(img, mx + 3, yy, "br0")
		for sg in [-1, 1]:
			curve(img, [V(mx + sg * 12, HINGE - 2), V(mx + sg * 3, 56)], "br0")
		yard(img, mx, 78, 40, true, V(mx, 50))
		if mi == 1:
			flag(img, mx + 5, 50, false)
		else:
			pennant(img, mx + 5, 49)
	else:
		var tip := V(mx - 60, HINGE - 16)
		cap(img, V(mx, HINGE - 2), tip, 4.5, "ink")
		cap(img, V(mx, HINGE - 2), tip, 3.5, "br1")
		curve(img, [V(mx - 1, HINGE - 5), tip + V(0, -3)], "br3")
		# a verga de cima arriada, em cima da de baixo
		yard(img, mx, 126, 40, true, V(mx, HINGE + 3))
		if mi == 1:
			flag(img, int(tip.x) - 5, int(tip.y), true)
	# o cesto (gávea): a plataforma na dobradiça
	L.R(img, mx - 15, HINGE - 3, 30, 5, "ink")
	L.R(img, mx - 14, HINGE - 2, 28, 2, "br2")
	L.R(img, mx - 14, HINGE - 2, 28, 1, "br3")
	for k in range(-12, 13, 4):
		P(img, mx + k, HINGE + 1, "br0")

func yard(img: Image, mx: int, vy: int, hl: int, furled: bool, lift_from: Vector2) -> void:
	var a := V(mx - hl * 0.7, vy + 12)
	var b := V(mx + hl * 0.7, vy - 12)
	curve(img, [lift_from, a], "br0")
	curve(img, [lift_from, b], "br0")
	cap(img, a + V(0, 2), b + V(0, 2), 4.5 if furled else 2.2, "ink")
	if furled:
		for i in 30:
			var p := a.lerp(b, i / 29.0) + V(0, 3)
			L.ellipse(img, p.x, p.y, 2.5, 2.5, "g3" if i % 7 else "br0")
			P(img, int(p.x), int(p.y) - 1, "cream")
	else:
		# os rizes soltos pendurados
		for i in range(2, 28, 5):
			var p := a.lerp(b, i / 29.0)
			curve(img, [p + V(0, 2), p + V(1, 9 + (i % 3) * 2)], "br0")
	cap(img, a, b, 1.2, "br2")

func flag(img: Image, x: int, y: int, limp: bool) -> void:
	## a bandeira do capitão: âncora com um ponto de interrogação ("onde é o porto?"), em pano creme
	var rows := [
		"..#.....###.",
		".###...#...#",
		"..#........#",
		"..#.......#.",
		"#.#.#....#..",
		".###.....#..",
		"..#.........",
		".........#..",
	]
	if not limp:
		for yy in 15:
			for xx in 26:
				var wv := int(round(sin(xx * 0.35) * 1.5))
				var c := "cream" if xx < 25 else "ink"
				if yy == 0 or yy == 14:
					c = "ink"
				elif xx < 25 and xx > 18 and yy > 9:
					c = "g3"
				P(img, x + xx, y + yy + wv, c)
		for j in rows.size():
			for i in (rows[j] as String).length():
				if rows[j][i] == "#":
					P(img, x + 4 + i, y + 3 + j + int(round(sin((4 + i) * 0.35) * 1.5)), "ink")
	else:
		# sem vento (o navio passando devagar debaixo do viaduto): pendurada na ponta do mastaréu
		for yy in 22:
			for xx in 12:
				var c := "cream" if (xx + yy / 6) % 5 else "g3"
				if xx == 0 or xx == 11 or yy == 21:
					c = "ink"
				P(img, x + xx + int(round(sin(yy * 0.4) * 0.8)), y + yy, c)
		L.R(img, x + 5, y + 6, 1, 8, "ink")
		L.R(img, x + 3, y + 7, 5, 1, "ink")
		L.R(img, x + 3, y + 13, 5, 1, "ink")

func pennant(img: Image, x: int, y: int) -> void:
	## flâmula vermelha comprida no mastro de ré
	for xx in 30:
		var hw := int(3.0 * (1.0 - xx / 30.0)) + 1
		var wv := int(round(sin(xx * 0.3) * 1.5))
		for yy in range(-hw, hw + 1):
			P(img, x + xx, y + yy + wv + hw, "ink" if absi(yy) == hw else ("r2" if yy < 0 else "r1"))

func lampiao(img: Image, x: int, y: int) -> void:
	L.R(img, x - 3, y, 7, 2, "ink")
	L.R(img, x - 4, y + 2, 9, 9, "ink")
	L.R(img, x - 3, y + 3, 7, 7, "y1")
	L.R(img, x - 1, y + 4, 3, 4, "y2")
	L.R(img, x - 3, y + 3, 1, 7, "br1")
	L.R(img, x + 3, y + 3, 1, 7, "br1")
	L.R(img, x - 4, y + 11, 9, 2, "ink")
	P(img, x, y - 1, "br1")

func barril(img: Image, x: int, bot: int) -> void:
	L.R(img, x - 8, bot - 22, 17, 22, "ink")
	for yy in range(bot - 21, bot - 1):
		var bulge := 1 if absi(yy - (bot - 11)) < 6 else 0
		L.R(img, x - 7 - bulge + 1, yy, 15 + bulge * 2 - 2, 1, "br1")
		P(img, x - 6, yy, "br2")
		P(img, x + 6, yy, "br0")
	for hy in [bot - 19, bot - 11, bot - 4]:
		L.R(img, x - 7, hy, 15, 1, "st1")
	L.R(img, x - 7, bot - 22, 15, 2, "br2")
	L.ellipse(img, x + 0.5, bot + 0.5, 10.0, 2.0, "ink")

func rolo(img: Image, x: int, bot: int) -> void:
	for k in 4:
		L.ring(img, x + 0.5, bot - 2.5 - k * 1.5, 11.0 - k * 1.5, 4.0 - k * 0.6, 1.4, "br3" if k % 2 else "br2")
	L.ring(img, x + 0.5, bot - 2.5, 11.5, 4.5, 0.8, "ink")

func caixote(img: Image, x: int, bot: int) -> void:
	## caixote de carga com a marca do capitão em estêncil (a âncora com ?)
	L.R(img, x - 14, bot - 22, 28, 22, "ink")
	L.R(img, x - 13, bot - 21, 26, 20, "br2")
	L.R(img, x - 13, bot - 21, 26, 1, "br3")
	for yy in [bot - 14, bot - 7]:
		L.R(img, x - 13, yy, 26, 1, "br1")
	L.line(img, x - 12, bot - 2, x + 11, bot - 20, "br1")
	pmap(img, x - 6, bot - 17, [
		".#...###",
		"###.#...#",
		".#.....#.",
		".#....#..",
		"#.#.#.#..",
		".###.....",
		"......#..",
	], {"#": "br0"})

func sail_draped(img: Image) -> void:
	## A VITÓRIA: a vela grande soltou da verga do mastro de ré, caiu por cima do navio e ficou pendurada no cabo dos
	## lampiões como um lençol no varal. O lampião da esquerda continua aceso atrás do pano (o pano acende por dentro).
	var x0 := 60
	var x1 := 304
	for x in range(x0, x1 + 1):
		var cy := cable_y(x, 22.0)
		var u := float(x - x0) / float(x1 - x0)
		var hem := cy + 80.0 + sin(u * 9.0) * 4.0 + sin(u * 23.0) * 1.5 - pow(absf(u - 0.5) * 2.0, 3.0) * 30.0
		for y in range(int(cy) - 1, int(hem) + 2):
			var v := (y - cy) / maxf(1.0, hem - cy)
			var fold := sin(u * 38.0 + v * 2.5) * 0.6 + sin(u * 11.0 - v) * 0.4
			var lv := 2.3 + fold * 0.8 - v * 0.4
			var c: String = rampc(["g1", "g2", "g3", "cream", "white"], lv, x, y)
			if fold < -0.72:
				c = "g1" if bayer(x, y) < 0.6 else "g0"
			if y >= int(hem) or y <= int(cy) - 1 or x == x0 or x == x1:
				c = "ink"
			P(img, x, y, c)
	# remendos (velas velhas) e a marca do capitão pintada e desbotada
	for r in [[94, 150, 14, 10, "br2"], [258, 140, 10, 12, "b1"], [150, 168, 12, 8, "r1"]]:
		L.R(img, r[0] - 1, r[1] - 1, r[2] + 2, r[3] + 2, "ink")
		L.R(img, r[0], r[1], r[2], r[3], r[4])
		for k in range(0, r[2], 2):
			P(img, r[0] + k, r[1], "cream")
	var ga: Image = L.blank(640, 360)
	anchor(ga, V(196, 140), 0.9, 0.08, "g1")
	L.text(ga, "?", 214, 150, "g1", 2)
	for y in range(110, 200):
		for x in range(150, 250):
			if ga.get_pixel(x, y).a > 0.0 and bayer(x, y) < 0.7 and img.get_pixel(x, y).a > 0.0 and img.get_pixel(x, y) != L.C.ink:
				P(img, x, y, "g1")
	# o lampião aceso por trás: o pano esquenta em volta dele
	var lc := V(LAMPS[0], 132)
	var tint := {"g0": "br1", "g1": "br2", "g2": "br3", "g3": "y0", "cream": "y1", "white": "y2"}
	for y in range(96, 176):
		for x in range(170, 264):
			var d := Vector2(x - lc.x, (y - lc.y) * 1.2).length()
			if d > 34.0:
				continue
			var c: Color = img.get_pixel(x, y)
			if bayer(x, y) < (1.0 - d / 34.0) * 1.1:
				for k in tint:
					if c == L.C[k]:
						P(img, x, y, tint[k])
						break
	# pingos da bainha molhada
	for i in 14:
		var x := x0 + 10 + i * 17
		var u := float(x - x0) / float(x1 - x0)
		var hem := cable_y(x, 22.0) + 80.0 + sin(u * 9.0) * 4.0 + sin(u * 23.0) * 1.5 - pow(absf(u - 0.5) * 2.0, 3.0) * 30.0
		P(img, x, int(hem) + 2 + i % 3, "b3")
		if i % 2 == 0:
			P(img, x, int(hem) + 6 + i % 4, "b3")

func anchor(im: Image, top: Vector2, s: float, ang: float, c: String) -> void:
	## âncora de cepo: argola, cepo, haste, braços curvos com patas
	var dir := Vector2(sin(ang), cos(ang))
	var nrm := Vector2(dir.y, -dir.x)
	var bot := top + dir * 30.0 * s
	L.ring(im, top.x, top.y - 3 * s, 3.0 * s, 3.0 * s, 1.5, c)
	cap(im, top - nrm * 9.0 * s, top + nrm * 9.0 * s, 1.2 * s, c)
	cap(im, top, bot, 1.8 * s, c)
	for sg in [-1.0, 1.0]:
		var prev := bot
		for i in range(1, 9):
			var a := float(i) / 8.0 * 1.3
			var p: Vector2 = bot + nrm * sg * sin(a) * 13.0 * s - dir * (1.0 - cos(a)) * 13.0 * s
			cap(im, prev, p, 1.6 * s, c)
			prev = p
		L.ellipse(im, prev.x, prev.y, 3.0 * s, 3.0 * s, c)

func pombo(img: Image, x: int, feet: int, peck: bool, flip: bool) -> void:
	## pombo de praça que subiu a bordo (o capitão chama de papagaio o dele; estes são da cidade)
	var rows := [
		".gg.....",
		"gwdg....",
		"ygg.....",
		".gsgggg.",
		".gsssgdd",
		"..gggg..",
		"...r.r..",
	]
	if peck:
		rows = [
			"........",
			"........",
			"...gggg.",
			".ggsssgd",
			"gwgsssdd",
			"yggggg..",
			"...r.r..",
		]
	var leg := {"g": "g2", "w": "white", "d": "d2", "y": "y0", "s": "g3", "r": "r2"}
	for j in rows.size():
		for i in 8:
			var ch: String = rows[j][i]
			if ch != "." and leg.has(ch):
				P(img, x - 5 + (7 - i if flip else i), feet - 7 + j, leg[ch])
	var hx := (x - 5 + (7 - 1 if flip else 1)) if not peck else (x - 5 + (7 - 1 if flip else 1))
	P(img, hx, feet - 6 if not peck else feet - 3, "ink")

func pombos(img: Image, f: int) -> void:
	for p in [[512, 0, false], [526, 1, true], [540, 0, false]]:
		var x: int = p[0]
		pombo(img, x, n_rail_top(x) - 1, (p[1] + f) % 2 == 1, p[2])

func n_ring(img: Image, front: Image) -> void:
	ring(img, front, {
		"skirt": func(im: Image) -> void:
			L.R(im, XL_B - 2, CANVAS_BOT + 1, XR_B - XL_B + 5, SKIRT_BOT - CANVAS_BOT, "ink")
			for y in range(CANVAS_BOT + 2, SKIRT_BOT):
				for x in range(XL_B - 1, XR_B + 2):
					var c := rampc(["br0", "br1"], 0.9 + (0.5 if (y - CANVAS_BOT) % 5 == 1 else 0.0), x, y)
					if (y - CANVAS_BOT) % 5 == 0:
						c = "ink"
					P(im, x, y, c)
			for x in range(XL_B - 1, XR_B + 2):
				P(im, x, CANVAS_BOT + 2, "br3" if x % 3 else "br2"),
		"canvas": func(im: Image, x: int, y: int) -> void:
			var xb := 320.0 + (x - 320.0) / kf(y)
			var c := rampc(["g2", "g3", "cream"], 1.25 + (hsh(int(xb / 6), y / 3, 61) - 0.5) * 0.5, x, y)
			if fposmod(xb, 48.0) < 0.9:
				c = "g2"
			if hsh(int(xb / 3), y / 2, 62) < 0.04:
				c = "g1"
			P(im, x, y, c)
			rose(im, x, y, "r1", "b1"),
		"post": func(im: Image, base: Vector2i, h: int, w: int, front_: bool) -> void:
			post_wood(im, base, h, w, front_),
		"rope": ["br3", "br1"],
	})

## mesma geometria do ringue da 10a. st: skirt(img), canvas(img,x,y), post(img, base, h, w, front), rope [c0, c1]
func ring(img: Image, front: Image, st: Dictionary) -> void:
	var xl_t := x_at(XL_B, CANVAS_TOP)
	var xr_t := x_at(XR_B, CANVAS_TOP)
	var h_back := int(round(POST_H * kf(CANVAS_TOP)))
	(st.skirt as Callable).call(img)
	for y in range(CANVAS_TOP, CANVAS_BOT + 1):
		var t := float(y - CANVAS_TOP) / float(CANVAS_BOT - CANVAS_TOP)
		var xl := lerpf(xl_t, float(XL_B), t)
		var xr := lerpf(xr_t, float(XR_B), t)
		for x in range(int(round(xl)), int(round(xr)) + 1):
			(st.canvas as Callable).call(img, x, y)
	var rp: Array = st.rope
	for p in [Vector2i(int(round(xl_t)), CANVAS_TOP), Vector2i(int(round(xr_t)), CANVAS_TOP)]:
		(st.post as Callable).call(img, p, h_back, 3, false)
	for i in 3:
		var yb := CANVAS_TOP - int(round(h_back * ROPE_F[i]))
		var x0 := int(round(xl_t)) + 2
		var w := int(round(xr_t - xl_t)) - 3
		for x in range(x0, x0 + w):
			var sag := int(round(1.5 * sin(PI * float(x - x0) / w)))
			P(img, x, yb + sag, rp[0])
			P(img, x, yb + sag + 1, rp[1])
	for side in [[XL_B, xl_t], [XR_B, xr_t]]:
		var xf: int = side[0]
		var xb := int(round(float(side[1])))
		for tgt in [img, front]:
			for i in 3:
				var yf := CANVAS_BOT - int(round(POST_H * ROPE_F[i]))
				var yb := CANVAS_TOP - int(round(h_back * ROPE_F[i]))
				L.line(tgt, xf, yf, xb, yb, rp[0])
				L.line(tgt, xf, yf + 1, xb, yb + 1, rp[1])
				L.line(tgt, xf, yf + 2, xb, yb + 1, "ink")
			(st.post as Callable).call(tgt, Vector2i(xf, CANVAS_BOT), POST_H, 5, true)

func in_canvas(x: int, y: int) -> bool:
	if y < CANVAS_TOP or y > CANVAS_BOT:
		return false
	var t := float(y - CANVAS_TOP) / float(CANVAS_BOT - CANVAS_TOP)
	return x >= lerpf(x_at(XL_B, CANVAS_TOP), XL_B, t) and x <= lerpf(x_at(XR_B, CANVAS_TOP), XR_B, t)

func rose(img: Image, x: int, y: int, c1: String, c2: String) -> bool:
	## rosa dos ventos pintada na lona (lona de vela velha), em perspectiva (achatada 0.3)
	var v := Vector2(x - 320.0, (y - 302.0) / 0.3)
	var d := v.length()
	if absf(d - 44.0) < 1.6:
		return P_(img, x, y, c1)
	if absf(d - 39.0) < 1.0:
		return P_(img, x, y, c2)
	if d < 40.0:
		var a := fposmod(atan2(v.y, v.x), TAU / 8.0)
		var aa := absf(a - TAU / 16.0)
		var pt := TAU / 16.0 - aa
		var big := posmod(int(round(atan2(v.y, v.x) / (TAU / 8.0))), 2) == 0
		var lim := 38.0 if big else 24.0
		var wdt := (1.0 - d / lim) * 0.32
		if d < lim and pt < wdt * 0.6 + 0.02:
			return P_(img, x, y, c1 if a < TAU / 16.0 else c2)
	return false

func P_(img: Image, x: int, y: int, c) -> bool:
	P(img, x, y, c)
	return true

func post_wood(img: Image, base: Vector2i, h: int, w: int, front: bool, wrap := "br3") -> void:
	## poste de verga velha (cabeço), amarrado com voltas de cabo
	var x0 := base.x - w / 2
	L.R(img, x0 - 1, base.y - h - 2, w + 2, h + 3, "ink")
	L.R(img, x0, base.y - h - 1, w, h + 1, "br1")
	L.R(img, x0, base.y - h - 1, 1, h + 1, "br2")
	L.R(img, x0 + w - 1, base.y - h - 1, 1, h + 1, "br0")
	if front:
		var top := base.y - h + 2
		var ph := int(h * 0.82)
		L.R(img, base.x - 5, top - 1, 11, ph + 2, "ink")
		for yy in range(top, top + ph):
			var c := wrap if (yy % 3) != 0 else "br1"
			L.R(img, base.x - 4, yy, 9, 1, c)
			P(img, base.x - 4, yy, "br2" if yy % 3 else "br0")
			P(img, base.x + 4, yy, "br0")
		for k in [0.0, 0.5, 1.0]:
			L.R(img, base.x - 5, top + int(ph * k) - 1, 11, 2, "ink")
	else:
		for k in 3:
			L.R(img, x0 - 1, base.y - h + 2 + k * int(h * 0.3), w + 2, 2, wrap)
	L.R(img, x0 - 2, base.y - h - 3, w + 4, 2, "ink")
	L.R(img, x0 - 1, base.y - h - 3, w + 2, 1, "y0")

func n_light(img: Image) -> void:
	## a luz do navio fica no navio: os 3 lampiões e o chão do ringue (não ilumina a avenida lá longe)
	for lx in LAMPS:
		warm(img, V(lx, 132), 8.0, 90.0, 0.55, 1.0)
	warm(img, V(320, 300), 60.0, 200.0, 0.4, 2.4)
	glow(img, V(320, 300), 30.0, 160.0, 0.5, 2.4, func(x, y): return in_canvas(x, y))

func ship_full(st: Dictionary) -> Image:
	var sh := n_ship(st)
	var front: Image = L.blank(640, 360)
	n_ring(sh, front)
	n_light(sh)
	ROPES_RAW = front
	return sh

func n_front(state: String, f: int) -> Image:
	## o público da frente: os cantos da amurada de cá, o lampião do canto (chama mexendo), o rolo, o barril, a corrente e o
	## menino que subiu escondido, espiando atrás do barril. Nada no meio (x 138..502).
	var img: Image = L.blank(640, 360)
	for side in [-1, 1]:
		for x in 640:
			var d := (138 - x) if side < 0 else (x - 502)
			if d <= 0:
				continue
			var top := 360 - int(minf(d, 120) * 0.22)
			for y in range(top, 360):
				P(img, x, y, rampc(["ink", "br0", "br1"], 1.6 - float(y - top) * 0.1, x, y))
			P(img, x, top, "br3")
			P(img, x, top - 1, "ink")
	# o lampião do canto, num pé de ferro preso na amurada
	L.R(img, 15, 320, 4, 40, "ink")
	L.R(img, 16, 320, 2, 40, "st1")
	L.R(img, 15, 319, 14, 2, "ink")
	L.R(img, 26, 321, 1, 3, "ink")
	L.R(img, 22, 324, 9, 2, "ink")
	L.R(img, 21, 326, 11, 12, "ink")
	L.R(img, 22, 327, 9, 10, "y1")
	L.R(img, 22, 327, 1, 10, "br1")
	L.R(img, 30, 327, 1, 10, "br1")
	if f == 0:
		L.R(img, 25, 330, 3, 5, "y2")
	else:
		L.R(img, 25, 328, 3, 7, "y2")
		P(img, 26, 327, "white")
	L.R(img, 21, 337, 11, 2, "ink")
	glow(img, V(26, 332), 6.0, 26.0 + f * 4.0, 0.8)
	rolo(img, 56, 354)
	barril(img, 92, 362)
	for k in 12:
		L.ellipse(img, 548 + k * 4, 352 - (k % 2), 2.0, 1.4, "st1" if k % 2 else "st0")
	barril(img, 604, 362)
	# o menino espiando por cima do barril (de costas: cabelo e as orelhas)
	var hy := 336 if f == 0 else 331
	L.ellipse(img, 604.5, hy + 0.5, 6.0, 5.5, "ink")
	L.ellipse(img, 604.5, hy + 0.5, 5.0, 4.5, "br0")
	P(img, 602, hy - 3, "br1")
	P(img, 604, hy - 4, "br1")
	P(img, 598, hy + 1, "sk1")
	P(img, 611, hy + 1, "sk1")
	if f == 1:
		L.R(img, 596, 339, 3, 2, "sk1")
		L.R(img, 610, 339, 3, 2, "sk1")
		P(img, 596, 339, "ink")
		P(img, 612, 339, "ink")
	L.R(img, 594, 340, 22, 1, "ink")
	if state == "nav":
		var rng := RandomNumberGenerator.new()
		rng.seed = 31 + f * 7
		for i in 200:
			var x := rng.randi_range(0, 136) if i % 2 == 0 else rng.randi_range(504, 639)
			var y := rng.randi_range(314, 359)
			if img.get_pixel(x, y).a == 0.0 and i % 3 == 0:
				P(img, x, y, "white" if i % 4 == 0 else "b3")
			elif img.get_pixel(x, y).a > 0.0 and i % 5 == 0:
				P(img, x, y, "b3")
	return img

# ================================================================== A1. A ARENA PARADA
func make_a1() -> void:
	var ship := ship_full({})
	var am: Image = L.blank(640, 360)
	for sd in [-1, 1]:
		amarra(am, sd, 0, amarra_pts(sd)[0])
	var bgs := []
	for stt in ["amarelo", "apagado", "verde"]:
		var w := n_street({"sem": stt})
		blit(w, ship, 0, 0)
		blit(w, am, 0, 0)
		vignette(w)
		hud(w)
		bgs.append(w)
	var bg: Image = bgs[0]
	check_hud(bg, "A1 bg")
	save_sheet("arena_naufragio_bg", CM + "arena_naufragio_bg.png", [bg], 0.0, {"pos": [0, 0],
		"note": "Fase 10c: ARENA PARADA do Capitão Naufrágio (antes do rio): o ringue no CONVÉS do navio encalhado atravessado na Avenida do Rio. Ringue com a mesma geometria das arenas (lona y 262..342, chão livre x 200..440, pés em y 318); a lona é pano de vela velho com a rosa dos ventos; os postes são cabeços amarrados; as cordas de trás dão volta no cabrestante; cabos de reforço dos postes da frente aos mastros; 3 lampiões no cabo entre os 2 mastros (a luz do ringue); o timão, a corrente da âncora até o escovém, barris, rolo e o caixote com a marca do capitão. Por cima da amurada (corrimão y 206, balaustrada aberta até 218): a avenida até o horizonte com o sulco reto que o casco abriu, a faixa de pedestre entrando por baixo do casco, bueiros em fileira nas sarjetas, o semáforo piscando amarelo (recorte arena_naufragio_semaforo), o ônibus parado com o motorista olhando, cones tombados, o pórtico ZONA PORTUÁRIA 38 KM [ROT], as amarras do navio presas nos postes, prédios variados (sobrado, residencial com sacadas, comercial, torre de vidro, art déco), caixas-d'água, antenas, o outdoor do café e a cruz da farmácia; longe a cidade, a caixa-d'água do bairro e a lua. Mesmas camadas e posições das outras arenas (_bg 0,0; _crowd_back 0,180; _crowd_front 0,312; _ropes_side 0,196)."})
	# o semáforo piscando: recorte na posição exata
	var box := diff_box(bgs)
	var sf := []
	for im in bgs:
		sf.append((im as Image).get_region(box))
	save_sheet("arena_naufragio_semaforo", CM + "arena_naufragio_semaforo.png", sf, 1.5, {"pos": [box.position.x, box.position.y],
		"anim": {"pisca": [0, 1], "verde": [2]},
		"note": "Fase 10c: o SEMÁFORO da avenida (recorte exato, por cima do arena_naufragio_bg e abaixo do _crowd_back). 0 amarelo aceso (= o _bg), 1 apagado, 2 VERDE. Parado: pisca [0,1] a 1,5 qps (madrugada). No começo do momento ele fica verde (quadro 2) e daí entra o arena_naufragio_rio_sobe, que já tem o verde desenhado."})
	# cordas laterais e postes da frente: os mesmos pixels do _bg
	ROPES_LAYER = L.blank(640, ROPES_H)
	for y in range(ROPES_Y, ROPES_Y + ROPES_H):
		for x in 640:
			if ROPES_RAW.get_pixel(x, y).a > 0.0:
				ROPES_LAYER.set_pixel(x, y - ROPES_Y, bg.get_pixel(x, y))
	check_layer(ROPES_LAYER, "A1 ropes_side (chão livre)", 200, 440)
	save_sheet("arena_naufragio_ropes_side", CM + "arena_naufragio_ropes_side.png", [ROPES_LAYER], 0.0, {"pos": [0, ROPES_Y],
		"note": "Fase 10c: as cordas laterais (cabo de navio creme) e os 2 cabeços da frente do ringue, por cima dos lutadores (z 330). São os mesmos pixels do _bg (parado não muda nada). Vale para o A1, o A2 (rio_sobe), o A3 (nav_navio) e a vitória: o ringue é o mesmo em todos. 0 px no chão livre (x 200..440)."})
	# o público de trás: a vizinhança nas calçadas de perto (de pijama, filmando) e os pombos na amurada
	var cb := []
	for f in 2:
		var lay: Image = L.blank(640, 360)
		street_people(lay, f, 0.0)
		mask_out(lay, ship)
		mask_out(lay, am)
		pombos(lay, f)
		cb.append(lay.get_region(Rect2i(0, CROWD_Y, 640, 100)))
	save_sheet("arena_naufragio_crowd_back", CM + "arena_naufragio_crowd_back.png", cb, 3.0, {"pos": [0, CROWD_Y],
		"note": "Fase 10c: o público de trás do A1: a vizinhança que desceu de pijama para as calçadas de perto (listras de pijama, chinelo, 2 filmando com o celular aceso) e 3 pombos de praça no corrimão da amurada, à direita. Quadro 1 = acenam e os pombos bicam. Tocar [0,1] a 3 qps. Recortado onde o navio (balaustrada, mastros, cordame, ringue) e as amarras ficam na frente. Só no A1: no rio_sobe, no A3 e na vitória use arena_naufragio_nav_crowd_back (só os pombos), porque a vizinhança já está desenhada nos quadros do momento (com a água pela canela)."})
	var fr := []
	for f in 2:
		fr.append(n_front("parado", f).get_region(Rect2i(0, FRONT_Y, 640, 48)))
	check_layer(fr[0], "A1 crowd_front q0 (meio)", 138, 502)
	check_layer(fr[1], "A1 crowd_front q1 (meio)", 138, 502)
	save_sheet("arena_naufragio_crowd_front", CM + "arena_naufragio_crowd_front.png", fr, 2.0, {"pos": [0, FRONT_Y],
		"note": "Fase 10c: a frente do convés (seco): os cantos da amurada de cá, o lampião do canto num pé de ferro (a chama mexe), rolo de cabo, barril, a corrente, e o MENINO que subiu escondido, de costas, espiando por cima do barril (quadro 1 = a cabeça sobe e as mãos aparecem). Laço a 2 qps. Nada no meio (x 138..502). Vale também para a vitória (o navio parado)."})
	SCN["a1_bg"] = bg
	SCN["a1"] = layered(bg, cb[0], fr[0], true, "guarda")
	SCN["a1_q1"] = layered(bg, cb[1], fr[1], false, "")

func mask_out(lay: Image, m: Image) -> void:
	for y in lay.get_height():
		for x in lay.get_width():
			if m.get_pixel(x, y).a > 0.0:
				lay.set_pixel(x, y, Color(0, 0, 0, 0))

# ================================================================== A2. O MOMENTO: A AVENIDA VIRA RIO
const A2_FR := [
	{"s": 0.0, "wl": 0.0, "tilt": 0.0, "am": [0, 0], "ship": "seco"},
	{"s": 0.35, "wl": 0.15, "tilt": 0.0, "am": [0, 0], "ship": "seco", "lids": true},
	{"s": 0.8, "wl": 0.45, "tilt": 0.0, "am": [0, 0], "ship": "seco"},
	{"s": 1.0, "wl": 0.8, "tilt": 0.0, "am": [0, 0], "ship": "seco"},
	{"s": 1.0, "wl": 1.12, "tilt": 1.0, "am": [2, 0], "ship": "rio"},
	{"s": 0.9, "wl": 1.2, "tilt": 3.0, "am": [1, 2], "ship": "rio"},
	{"s": 0.6, "wl": 1.25, "tilt": 2.0, "am": [1, 1], "ship": "rio"},
	{"s": 0.6, "wl": 1.25, "tilt": 2.0, "am": [1, 1], "ship": "rio", "onda": true},
]

func make_a2() -> void:
	var ships := {"seco": ship_full({}), "rio": ship_full({"wet": true, "spray": true})}
	var frames := []
	for p in A2_FR:
		var w := n_street({"sem": "verde", "wl": p.wl, "s": p.s, "lids": p.get("lids", false), "ppl": true})
		var tilt: float = p.tilt
		if tilt != 0.0:
			w = rotate_img(w, tilt)
		var sh: Image = ships[p.ship]
		if p.get("onda", false):
			onda(w)
		blit(w, sh, 0, 0)
		var am: Image = L.blank(640, 360)
		for i in 2:
			var sd := -1 if i == 0 else 1
			amarra(am, sd, p.am[i], rot_pt(amarra_pts(sd)[0], tilt))
		blit(w, am, 0, 0)
		vignette(w)
		hud(w)
		frames.append(w)
	check_hud(frames[5], "A2 rio_sobe q5")
	save_sheet("arena_naufragio_rio_sobe", CM + "arena_naufragio_rio_sobe.png", frames, 0.0, {"pos": [0, 0],
		"anim": {"sobe": [0, 1, 2, 3, 4, 5, 6], "boia": [5, 6], "vira": [7], "curta": [0, 3, 5, 7]},
		"note": "Fase 10c: O MOMENTO, A AVENIDA VIRA RIO (relógio parado), 8 quadros 640x360 NO LUGAR do arena_naufragio_bg (mesmo ringue, mesmas cordas: o _ropes_side e o _crowd_front continuam por cima). 0 o semáforo fica VERDE; 1 as tampas dos bueiros pulam e sai o 1º jato; 2 todos os bueiros cospem em fileira até o horizonte e a água sobe pelas sarjetas; 3 a pista inteira vira espelho (a cidade e a lua refletidas); 4 a água cobre a calçada (a vizinhança fica com água pela canela), o navio desencalha (o mundo inclina 1 grau) e a AMARRA DA ESQUERDA ESTOURA (o estalo); 5 o navio boia (3 graus), respingo por cima da amurada, a da DIREITA estoura; 6 boiando (2 graus), as 2 amarras arrebentadas; 7 a VIRADA: a onda do desencalhe passa por cima da amurada e cobre a avenida, e nesse quadro corta para o A3 (navegando). Tempos: 1ª vez 'sobe' a 0,6 s por quadro + 'vira' 0,3 s (~4,5 s); depois 'curta' a 0,4 s (~1,6 s); pulável. Durante o momento troque o _crowd_back pelo arena_naufragio_nav_crowd_back (a vizinhança já está nos quadros). A fala 'rio à vista!' entra no quadro 5 [ROT]. Sem modulate."})
	SCN["a2"] = frames

func onda(img: Image) -> void:
	## a virada: a onda do desencalhe sobe por cima da amurada e cobre a avenida (corte para o A3)
	for x in 640:
		var crest := 74.0 + 24.0 * sin(x * 0.018 + 1.0) + 9.0 * sin(x * 0.07)
		for y in range(46, 300):
			if y < crest - 4:
				if hsh(x, y, 19) < 0.06 * (1.0 - clampf((crest - y) / 50.0, 0.0, 1.0)):
					P(img, x, y, "white")
				continue
			var d := y - crest
			var c := "b1"
			if d < 3:
				c = "white"
			elif d < 8:
				c = "b3" if bayer(x, y) < 0.6 else "white"
			elif d < 20:
				c = rampc(["b1", "b2", "b3"], 2.0 - (d - 8) / 8.0, x, y)
			else:
				c = rampc(["b0", "b1", "b2"], 1.3 + sin(x * 0.2 + y * 0.05) * 0.5, x, y)
				if hsh(x / 2, y / 6, 23) < 0.07:
					c = "b3"
			P(img, x, y, c)

# ================================================================== A3. NAVEGANDO
## O navio virou e segue pela avenida alagada: a câmera anda junto, as fachadas da calçada de lá passam da direita para a
## esquerda. Camadas (de trás para a frente): céu e lua parados / cidade longe 0,3x (laço 640) / fachadas 1x (laço 1280) /
## água 1x (laço 1280, 4 quadros) / viaduto 1,2x (de vez em quando) / navio e ringue parados.
func facade(img: Image, x: int, w: int, top: int, bot: int, ramp: Array, seed_: int, floors: int, o := {}) -> void:
	## fachada de frente. o.style: res (sacadas), com (janelas em fita), deco (pilastras, coroamento escalonado), vidro
	## (torre envidraçada), sobrado (beiral de telha, venezianas, floreiras), galpao (frontão curvo). o.roof: tank, antena,
	## varal, outdoor, luz. o.custom = o térreo é desenhado à parte (loja com nome)
	var sty: String = o.get("style", "res")
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	L.R(img, x, top, w, bot - top, "ink")
	for y in range(top + 1, bot):
		for xx in range(x + 1, x + w - 1):
			var lv := 1.0 + (hsh(xx / 2, y / 3, seed_) - 0.5) * 0.4
			if xx < x + 3:
				lv += 0.5
			elif xx > x + w - 4:
				lv -= 0.4
			P(img, xx, y, rampc(ramp, lv, xx, y))
	var shop_h: int = o.get("shop", 24)
	var lit_p: float = o.get("lit", 0.55)
	var fh := float(bot - shop_h - top - 6) / maxf(1.0, floors)
	var cols: int = o.get("cols", maxi(2, w / 22))
	match sty:
		"res", "com":
			L.R(img, x - 1, top, w + 2, 2, ramp[2])
			L.R(img, x - 1, top + 2, w + 2, 1, "ink")
		"deco":
			for t in 2:
				var tw := int(w * (0.66 - t * 0.3))
				var tx := x + (w - tw) / 2
				var ty := top - 10 * (t + 1)
				L.R(img, tx, ty, tw, 11, "ink")
				for yy in range(ty + 1, ty + 10):
					for xx in range(tx + 1, tx + tw - 1):
						P(img, xx, yy, rampc(ramp, 1.1 + (0.5 if xx < tx + 3 else 0.0), xx, yy))
				L.R(img, tx - 1, ty, tw + 2, 2, ramp[2])
				for xx in range(tx + 3, tx + tw - 3, 5):
					L.R(img, xx, ty + 4, 2, 4, "y0" if hsh(xx, ty, seed_) < 0.5 else "d1")
			L.R(img, x - 1, top, w + 2, 2, ramp[2])
			L.R(img, x - 1, top + 2, w + 2, 1, "ink")
		"vidro":
			L.R(img, x, top, w, 2, "b2")
		"sobrado":
			for yy in range(top - 12, top):
				var t := float(yy - (top - 12)) / 12.0
				var xl := int(lerpf(x + w * 0.16, x - 4, t))
				var xr := int(lerpf(x + w * 0.84, x + w + 4, t))
				for xx in range(xl, xr):
					var c := "r1" if posmod(yy - top, 3) != 0 else "r0"
					if posmod(xx + (yy / 3) * 2, 5) == 0:
						c = "r0"
					if xx == xl or xx == xr - 1:
						c = "ink"
					P(img, xx, yy, c)
				P(img, xl - 1, yy, "ink")
			L.R(img, x - 5, top - 1, w + 10, 2, "ink")
			L.R(img, x - 4, top - 1, w + 8, 1, "r2")
			L.R(img, x + w - 26, top - 20, 7, 10, "ink")
			L.R(img, x + w - 25, top - 19, 5, 9, "r1")
		"galpao":
			for xx in range(x - 2, x + w + 2):
				var u := (xx - x - w / 2.0) / (w / 2.0 + 2.0)
				var hgt := int(16.0 * sqrt(maxf(0.0, 1.0 - u * u)))
				L.R(img, xx, top - hgt, 1, hgt + 1, "ink")
				if hgt > 1:
					for yy in range(top - hgt + 1, top + 1):
						P(img, xx, yy, rampc(ramp, 1.3, xx, yy))
			L.R(img, x - 2, top, w + 4, 2, ramp[2])
			L.ellipse(img, x + w / 2.0, top - 7.0, 5.0, 5.0, "ink")
			L.ellipse(img, x + w / 2.0, top - 7.0, 4.0, 4.0, "y0")
			L.R(img, x + w / 2, top - 11, 1, 8, "ink")
			L.R(img, x + w / 2 - 4, top - 7, 9, 1, "ink")
	# janelas
	var b0 := bot - shop_h
	match sty:
		"res":
			for f in floors:
				var wy := top + 6 + int(f * fh)
				var wh := int(fh * 0.55)
				for c in cols:
					var wx := x + int((c + 0.5) * float(w) / cols) - 3
					window(img, wx, wy, 6, wh, rng, lit_p, ramp)
					if o.get("balcony", false) and f > 0 and (c + f) % 2 == 0:
						var by := wy + wh + 2
						L.R(img, wx - 3, by, 12, 2, "g1")
						L.R(img, wx - 3, by + 2, 12, 1, "ink")
						for bx in range(wx - 3, wx + 9, 2):
							L.R(img, bx, by - 4, 1, 4, "ink")
						L.R(img, wx - 3, by - 5, 12, 1, "ink")
						P(img, wx - 2, by + 3, "ink")
						P(img, wx + 7, by + 3, "ink")
						if rng.randf() < 0.5:
							person(img, wx + 2 + rng.randi_range(-1, 2), by, 9, ["b1", "r1", "gr1", "p1"][rng.randi() % 4], "y0", rng.randi() % 2, -1, ["", "white", ""][rng.randi() % 3])
						elif rng.randf() < 0.4:
							for k in 3:
								L.R(img, wx - 2 + k * 4, by - 3, 2, 3, ["gr2", "r2", "gr1"][k])
		"com":
			for f in floors:
				var wy := top + 6 + int(f * fh)
				var wh := int(fh * 0.5)
				L.R(img, x + 4, wy - 1, w - 8, wh + 2, "ink")
				for cx in range(x + 5, x + w - 5, 6):
					var r := rng.randf()
					var c := "y0" if r < lit_p * 0.8 else ("b1" if r < 0.85 else "d1")
					L.R(img, cx, wy, 5, wh, c)
					if c == "y0":
						L.R(img, cx, wy, 5, 1, "y1")
						if rng.randf() < 0.3:
							head_in_window(img, cx + 2, wy + wh - 6, "d1")
				L.R(img, x + 3, wy + wh + 1, w - 6, 1, ramp[2])
		"deco":
			var cw := float(w - 8) / cols
			for c in cols + 1:
				var px := x + 4 + int(c * cw)
				L.R(img, px - 1, top + 4, 3, b0 - top - 6, ramp[2])
				L.R(img, px + 2, top + 4, 1, b0 - top - 6, ramp[0])
			for f in floors:
				var wy := top + 7 + int(f * fh)
				var wh := int(fh * 0.66)
				for c in cols:
					var wx := x + 4 + int((c + 0.5) * cw) - 2
					window(img, wx, wy, 4, wh, rng, lit_p, ramp)
					for k in range(0, 4, 2):
						P(img, wx + k, wy + wh + 2, ramp[0])
		"vidro":
			for wy in range(top + 4, b0 - 2, 7):
				for wx in range(x + 2, x + w - 5, 6):
					var r := rng.randf()
					var c := "b1"
					if r < 0.24:
						c = "y0"
					elif r < 0.62:
						c = "b2" if r < 0.45 else "b1"
					elif r < 0.7:
						c = "d1"
					if fposmod((wx - x) * 0.04 + (wy - top) * 0.012, 1.0) < 0.12 and c != "y0":
						c = "b3"
					L.R(img, wx, wy, 5, 5, c)
					if c == "y0":
						P(img, wx, wy, "y1")
						if rng.randf() < 0.25:
							L.R(img, wx + 2, wy + 2, 2, 3, "d1")
			L.R(img, x + w / 2, top - 6, 1, 6, "ink")
			P(img, x + w / 2, top - 7, "r2")
		"sobrado":
			for f in floors:
				var wy := top + 8 + int(f * fh)
				var wh := int(fh * 0.56)
				var n := maxi(2, w / 32)
				for c in n:
					var wx := x + int((c + 0.5) * float(w) / n) - 5
					window(img, wx, wy, 10, wh, rng, lit_p, ramp)
					var sh: String = o.get("shutter", "gr1")
					L.R(img, wx - 4, wy - 1, 3, wh + 2, "ink")
					L.R(img, wx + 11, wy - 1, 3, wh + 2, "ink")
					for yy in range(wy, wy + wh, 2):
						L.R(img, wx - 3, yy, 2, 1, sh)
						L.R(img, wx + 11, yy, 2, 1, sh)
					L.R(img, wx - 2, wy + wh + 1, 14, 3, "ink")
					for k in range(0, 12, 2):
						P(img, wx - 1 + k, wy + wh + 1, ["r2", "gr2", "p2", "gr2", "y1", "gr2"][k / 2])
						P(img, wx + k, wy + wh + 2, "gr1")
		"galpao":
			L.R(img, x + 8, top + 6, w - 16, 7, "ink")
			for wx in range(x + 9, x + w - 9, 6):
				L.R(img, wx, top + 7, 5, 5, "d1" if hsh(wx, top, seed_) < 0.6 else "b1")
	# térreo padrão
	if not o.get("custom", false):
		ground_floor(img, x, w, bot, shop_h, sty, ramp, rng)
	# coisas em cima da laje
	for item in o.get("roof", []):
		match item:
			"tank":
				var tx := x + int(w * 0.68)
				for lx in [tx - 8, tx + 7]:
					L.R(img, lx, top - 9, 2, 9, "ink")
				L.line(img, tx - 7, top - 2, tx + 7, top - 8, "d2")
				L.R(img, tx - 12, top - 22, 25, 14, "ink")
				for yy in range(top - 21, top - 9):
					for xx in range(tx - 11, tx + 12):
						P(img, xx, yy, rampc(["d1", "st0", "st1", "st2"], 2.3 - (xx - tx + 11) * 0.08, xx, yy))
				L.R(img, tx - 11, top - 21, 23, 1, "st3")
				L.R(img, tx - 11, top - 15, 23, 1, "d1")
			"antena":
				for ax in [x + 14, x + 30]:
					L.R(img, ax, top - 16, 1, 16, "ink")
					for k in 3:
						L.R(img, ax - 4 + k, top - 15 + k * 3, 9 - k * 2, 1, "ink")
			"varal":
				L.R(img, x + 10, top - 13, 1, 13, "ink")
				L.R(img, x + w - 12, top - 13, 1, 13, "ink")
				L.line(img, x + 10, top - 12, x + w - 12, top - 11, "g1")
				for k in 6:
					var cx := x + 16 + k * 11
					if cx > x + w - 18:
						break
					var cc: String = ["white", "b2", "r2", "cream", "gr2", "y1"][k]
					L.R(img, cx - 1, top - 12, 7, 7 + k % 3, "ink")
					L.R(img, cx, top - 11, 5, 5 + k % 3, cc)
			"outdoor":
				outdoor(img, x + w / 2 - 34, top - 32)
			"luz":
				L.R(img, x + w / 2, top - 8, 1, 8, "ink")
				P(img, x + w / 2, top - 9, "r2")
				glow(img, V(x + w / 2, top - 9), 1.0, 6.0, 0.9)

func window(img: Image, wx: int, wy: int, ww: int, wh: int, rng: RandomNumberGenerator, lit_p: float, ramp: Array) -> void:
	L.R(img, wx - 1, wy - 1, ww + 2, wh + 2, "ink")
	var r := rng.randf()
	if r < lit_p:
		var tv := rng.randf() < 0.15
		L.R(img, wx, wy, ww, wh, "b2" if tv else "y0")
		L.R(img, wx, wy, ww, 1, "b3" if tv else "y1")
		P(img, wx + 1, wy + 1, "white" if tv else "y2")
		var q := rng.randf()
		if q < 0.5:
			head_in_window(img, wx + ww / 2, wy + wh - 6, "d1")
		elif q < 0.75:
			L.R(img, wx, wy, maxi(1, ww / 3), wh, "r1")
		elif q < 0.85:
			# vaso de planta na janela
			L.R(img, wx + 1, wy + wh - 3, 3, 3, "gr1")
			P(img, wx + 2, wy + wh - 4, "gr2")
	else:
		L.R(img, wx, wy, ww, wh, "d1" if r < 0.85 else "b0")
		P(img, wx + ww - 2, wy + 1, "b1")
	L.R(img, wx - 1, wy + wh + 1, ww + 2, 1, ramp[2])

func ground_floor(img: Image, x: int, w: int, bot: int, sh: int, sty: String, ramp: Array, rng: RandomNumberGenerator) -> void:
	## térreo: porta da portaria com a luz em cima e portas de aço baixadas dos lados (ou o saguão aceso da torre)
	L.R(img, x + 1, bot - sh, w - 2, 1, ramp[2])
	if sty == "vidro":
		L.R(img, x + 6, bot - sh + 4, w - 12, sh - 4, "ink")
		for yy in range(bot - sh + 5, bot):
			for xx in range(x + 7, x + w - 7):
				P(img, xx, yy, rampc(["b2", "b3", "y1"], 1.4 - (yy - bot + sh) * 0.05, xx, yy))
		L.R(img, x + w / 2 - 1, bot - 12, 3, 9, "d1")
		return
	var dx := x + w / 2 - 6
	L.R(img, dx - 1, bot - 19, 14, 19, "ink")
	L.R(img, dx, bot - 18, 12, 18, "br0")
	L.R(img, dx + 1, bot - 18, 10, 4, "y1")
	L.R(img, dx + 6, bot - 14, 1, 14, "ink")
	L.R(img, dx + 3, bot - 23, 6, 2, "ink")
	L.R(img, dx + 4, bot - 23, 4, 1, "y2")
	for side in [[x + 4, dx - 4], [dx + 16, x + w - 4]]:
		var a: int = side[0]
		var b: int = side[1]
		if b - a < 10:
			continue
		L.R(img, a - 1, bot - sh + 4, b - a + 2, sh - 4, "ink")
		if rng.randf() < 0.4:
			for yy in range(bot - sh + 5, bot):
				L.R(img, a, yy, b - a, 1, rampc(["y0", "y1"], 1.2 - (yy - bot + sh) * 0.04, a, yy))
			L.R(img, a, bot - sh + 5, b - a, 2, "r1" if rng.randf() < 0.5 else "gr1")
		else:
			for yy in range(bot - sh + 5, bot):
				L.R(img, a, yy, b - a, 1, "st1" if yy % 2 else "st0")
			L.R(img, a, bot - sh + 5, b - a, 1, "st2")

func outdoor(img: Image, x: int, y: int) -> void:
	## o outdoor do café (o mesmo da avenida, agora de frente): xícara, fumaça e o pão francês, sem letra
	for px in [x + 12, x + 54]:
		L.R(img, px, y + 26, 2, 8, "ink")
	L.R(img, x, y, 68, 27, "ink")
	for yy in range(y + 1, y + 26):
		for xx in range(x + 1, x + 67):
			P(img, xx, yy, rampc(["y0", "y1", "y2"], 1.5 - (yy - y) * 0.035, xx, yy))
	L.R(img, x + 12, y + 11, 18, 11, "ink")
	L.R(img, x + 13, y + 12, 16, 9, "br1")
	L.R(img, x + 13, y + 12, 16, 2, "br0")
	L.R(img, x + 14, y + 14, 3, 6, "br2")
	L.ring(img, x + 31.5, y + 16.5, 3.0, 3.0, 1.2, "br1")
	L.R(img, x + 9, y + 22, 24, 2, "cream")
	L.R(img, x + 9, y + 24, 24, 1, "g2")
	for k in 7:
		P(img, x + 19 + int(sin(k * 1.1) * 2.0), y + 9 - k, "white")
		P(img, x + 24 + int(sin(k * 1.1 + 1.5) * 2.0), y + 8 - k, "white")
	L.ellipse(img, x + 50.5, y + 17.5, 10.0, 5.0, "ink")
	L.ellipse(img, x + 50.5, y + 17.5, 9.0, 4.0, "br2")
	L.ellipse(img, x + 50.5, y + 16.5, 8.0, 2.5, "br3")
	for k in 3:
		L.line(img, x + 45 + k * 4, y + 18, x + 47 + k * 4, y + 14, "y1")
	for lx in [x + 18, x + 50]:
		L.R(img, lx - 2, y - 4, 5, 2, "ink")
		L.R(img, lx - 1, y - 4, 3, 1, "y2")

func loop_shop(img: Image, x: int, w: int, base: int, nome: String, aw: Array, kind: String, flood: bool) -> void:
	L.R(img, x, base - 30, w, 30, "ink")
	for yy in range(base - 29, base):
		for xx in range(x + 1, x + w - 1):
			P(img, xx, yy, rampc(["y0", "y1", "y2"], 1.4 - (yy - (base - 29)) * 0.035, xx, yy))
	if kind == "pao":
		for sy in [base - 22, base - 14]:
			L.R(img, x + 4, sy, w - 8, 1, "br1")
			for bx in range(x + 6, x + w - 6, 5):
				L.R(img, bx, sy - 2, 3, 2, "br3")
				P(img, bx + 1, sy - 2, "y1")
		# o balcão de vidro com os doces e o padeiro atrás
		L.R(img, x + w - 52, base - 10, 44, 8, "ink")
		L.R(img, x + w - 51, base - 9, 42, 6, "b3")
		for k in range(0, 40, 5):
			L.R(img, x + w - 49 + k, base - 7, 3, 2, ["r2", "br3", "cream", "y0"][(k / 5) % 4])
		person(img, x + w - 30, base - 9, 15, "white", "y2", 0, 4)
	else:
		L.R(img, x + 6, base - 14, w - 12, 6, "br1")
		L.R(img, x + 6, base - 14, w - 12, 1, "br3")
		for bx in range(x + 10, x + w - 10, 9):
			L.R(img, bx, base - 22, 2, 7, ["gr2", "br2", "cream"][bx % 3])
		for k in 3:
			L.R(img, x + w - 24, base - 8 - k * 3, 14, 2, "st2")
		# o Seu Amadeu atrás do balcão (careca, avental) e 2 fregueses que não arredam pé
		person(img, x + 40, base - 13, 14, "cream", "y2", 0)
		person(img, x + 12, base - 3, 16, "b1", "y1", 1, 2)
		person(img, x + 26, base - 3, 15, "r1", "y1", 0)
	if flood:
		L.R(img, x + 1, base - 5, w - 2, 5, "b1")
		for xx in range(x + 1, x + w - 1, 2):
			P(img, xx, base - 5, "b3")
	for yy in range(base - 42, base - 30):
		var t := float(yy - (base - 42)) / 12.0
		for xx in range(int(x - 4 * t), int(x + w + 4 * t)):
			var stripe := posmod(int((xx - x) / 6), 2) == 0
			P(img, xx, yy, aw[0] if stripe else aw[1])
	for xx in range(x - 4, x + w + 4, 3):
		P(img, xx, base - 30, "ink")
	var sw: int = L.text_w(nome) + 10
	L.R(img, x + w / 2 - sw / 2, base - 58, sw, 14, "ink")
	L.R(img, x + w / 2 - sw / 2 + 1, base - 57, sw - 2, 12, "r0")
	L.text_center(img, nome, x + w / 2, base - 54, "y1", 1)
	glow(img, V(x + w / 2, base - 51), 8.0, 34.0, 0.6, 2.0)

const OSMAR := [
	"...kkkkk....",
	"..kbssllk...",
	".kbssslllk..",
	".kgsssssssk.",
	".kgsksssksk.",
	".kgssssssk..",
	"..ksccccsk..",
	"...kssssk...",
	".kkknssnkkk.",
	"kttnnnnnnnk.",
	"ktttnnnnmmmk",
	"kntnnnnnmmmk",
	"knnnnnnnnmk.",
	"knnnnnnnnnk.",
]

func garagem(img: Image, x: int, base: int, flood: bool) -> void:
	## a GARAGEM da escola (onde tudo começou): portão de enrolar meio aberto com a luz lá dentro e o saco pendurado, a
	## placa pintada à mão, e na janela de cima o OSMAR (careca, bigode branco, camisa cinza-azulada, toalha no ombro),
	## de caneca na mão, olhando o navio passar sem se mexer
	L.R(img, x + 20, base - 44, 120, 44, "ink")
	for yy in range(base - 43, base - 24):
		L.R(img, x + 21, yy, 118, 1, "st1" if yy % 2 else "st2")
	L.R(img, x + 21, base - 25, 118, 1, "st3")
	for yy in range(base - 24, base):
		for xx in range(x + 21, x + 139):
			P(img, xx, yy, rampc(["br1", "y0", "y1"], 1.6 - (yy - (base - 24)) * 0.03, xx, yy))
	# o saco de pancada pendurado e o banco
	L.R(img, x + 44, base - 24, 1, 6, "ink")
	L.R(img, x + 40, base - 18, 9, 13, "ink")
	L.R(img, x + 41, base - 17, 7, 11, "r1")
	L.R(img, x + 41, base - 17, 2, 11, "r2")
	L.R(img, x + 96, base - 9, 20, 2, "br0")
	L.R(img, x + 98, base - 7, 2, 5, "br0")
	L.R(img, x + 112, base - 7, 2, 5, "br0")
	if flood:
		L.R(img, x + 21, base - 5, 118, 5, "b1")
		for xx in range(x + 21, x + 139, 2):
			P(img, xx, base - 5, "b3")
	L.R(img, x + 49, base - 58, 62, 12, "ink")
	L.R(img, x + 50, base - 57, 60, 10, "cream")
	L.text_center(img, "GARAGEM", x + 80, base - 55, "r1", 1)
	# a janela de cima com o Osmar
	var wx := x + 64
	var wy := base - 92
	L.R(img, wx - 1, wy - 1, 32, 24, "ink")
	L.R(img, wx, wy, 30, 22, "y1")
	L.R(img, wx, wy, 30, 2, "y2")
	L.R(img, wx + 22, wy + 2, 7, 18, "y0")
	pmap(img, wx + 6, wy + 6, OSMAR, {"k": "ink", "b": "br0", "s": "sk0", "l": "sk1", "g": "g1", "c": "cream", "n": "st1",
		"t": "cream", "m": "white"})
	P(img, wx + 15, wy + 4, "g3")
	P(img, wx + 16, wy + 3, "g3")
	P(img, wx + 15, wy + 2, "g3")
	L.R(img, wx - 3, wy + 22, 36, 2, "g2")
	L.R(img, wx - 3, wy + 24, 36, 1, "ink")
	glow(img, V(wx + 15, wy + 11), 14.0, 34.0, 0.5, 1.0)

func farmacia(img: Image, x: int, w: int, base: int, flood: bool) -> void:
	## a farmácia de plantão (a única loja aberta de madrugada): vitrine branca, prateleiras coloridas e a cruz verde acesa
	L.R(img, x + 6, base - 30, w - 12, 30, "ink")
	for yy in range(base - 29, base):
		for xx in range(x + 7, x + w - 7):
			P(img, xx, yy, rampc(["g3", "cream", "white"], 1.6 - (yy - base + 29) * 0.03, xx, yy))
	for sy in [base - 24, base - 17, base - 10]:
		L.R(img, x + 10, sy, w - 20, 1, "g2")
		for bx in range(x + 11, x + w - 12, 4):
			L.R(img, bx, sy - 3, 2, 3, ["r2", "b2", "gr2", "y0", "p2"][(bx / 4 + sy) % 5])
	person(img, x + w / 2 + 20, base - 3, 15, "white", "b3", 0)
	if flood:
		L.R(img, x + 7, base - 5, w - 14, 5, "b1")
		for xx in range(x + 7, x + w - 7, 2):
			P(img, xx, base - 5, "b3")
	L.R(img, x + 4, base - 34, w - 8, 4, "gr1")
	L.R(img, x + 4, base - 34, w - 8, 1, "gr2")
	var cx := x + w / 2
	var cy := base - 50
	L.R(img, cx - 10, cy - 4, 21, 9, "ink")
	L.R(img, cx - 4, cy - 10, 9, 21, "ink")
	L.R(img, cx - 9, cy - 3, 19, 7, "gr3")
	L.R(img, cx - 3, cy - 9, 7, 19, "gr3")
	L.R(img, cx - 7, cy - 1, 15, 3, "y2")
	L.R(img, cx - 1, cy - 7, 3, 15, "y2")
	glow(img, V(cx, cy), 9.0, 30.0, 0.7)

func n_loop(flood: bool) -> Image:
	## camada FACHADAS: a calçada de lá da Avenida do Rio, de frente, em laço de 1280 px. Nada que acende a menos de 60 px
	## da emenda (o laço fecha sem degrau)
	var img: Image = L.blank(LOOP_W, 360)
	var B := LOOP_BASE
	facade(img, 0, 112, 78, B, ["d1", "d2", "g0"], 31, 4, {"style": "res", "balcony": true, "lit": 0.6, "cols": 5, "roof": ["tank", "antena"]})
	facade(img, 112, 150, 108, B, ["b0", "b1", "b2"], 32, 2, {"style": "com", "shop": 40, "custom": true, "lit": 0.6})
	loop_shop(img, 118, 138, B, "PADARIA", ["r2", "cream"], "pao", flood)
	facade(img, 262, 118, 80, B, ["br0", "br1", "br2"], 33, 4, {"style": "deco", "lit": 0.55, "cols": 4, "roof": ["luz"]})
	facade(img, 380, 140, 128, B, ["gr0", "gr1", "gr2"], 34, 1, {"style": "sobrado", "shop": 40, "custom": true, "shutter": "br2", "lit": 0.7})
	loop_shop(img, 386, 128, B, "BOTECO", ["y0", "gr1"], "bar", flood)
	facade(img, 520, 104, 56, B, ["b0", "b1", "b2"], 35, 1, {"style": "vidro", "roof": ["luz"]})
	facade(img, 624, 96, 92, B, ["br0", "br1", "br2"], 36, 4, {"style": "res", "balcony": true, "lit": 0.6, "cols": 4, "roof": ["varal"]})
	facade(img, 720, 160, 106, B, ["st0", "st1", "st2"], 37, 1, {"style": "galpao", "shop": 48, "custom": true})
	garagem(img, 720, B, flood)
	facade(img, 880, 120, 134, B, ["br1", "br2", "br3"], 38, 1, {"style": "sobrado", "shutter": "gr1", "lit": 0.6})
	facade(img, 1000, 136, 96, B, ["d1", "d2", "g0"], 39, 3, {"style": "com", "shop": 34, "custom": true, "lit": 0.5})
	farmacia(img, 1000, 136, B, flood)
	facade(img, 1136, 144, 88, B, ["r0", "r1", "r2"], 40, 4, {"style": "res", "balcony": true, "lit": 0.55, "cols": 5, "roof": ["outdoor"]})
	L.R(img, 0, LOOP_TOP, 1, B - LOOP_TOP, "ink")
	# árvores e postes no meio-fio (dentro da água, quando alagado)
	for tx in [606, 1112]:
		L.R(img, tx - 2, B - 26, 5, 26, "ink")
		L.R(img, tx - 1, B - 26, 3, 26, "br0")
		for y in range(B - 52, B - 20):
			for xx in range(tx - 16, tx + 17):
				var v := Vector2((xx - tx) / 16.0, (y - (B - 37)) / 15.0)
				var d := v.length() + (hsh(xx / 2, y / 2, 35) - 0.5) * 0.3
				if d > 1.0:
					continue
				P(img, xx, y, "ink" if d > 0.9 else rampc(["ink", "gr0", "gr1", "gr2"], 1.6 - v.y * 0.8 - d * 0.5, xx, y))
	for lx in [104, 518, 700, 962, 1192]:
		L.R(img, lx - 1, B - 64, 3, 64, "ink")
		L.R(img, lx, B - 64, 1, 64, "g1")
		L.line(img, lx, B - 64, lx + 12, B - 66, "ink")
		L.R(img, lx + 8, B - 68, 9, 3, "ink")
		L.R(img, lx + 9, B - 67, 7, 2, "y1")
		warm(img, V(lx + 12, B - 50), 6.0, 46.0, 0.7, 0.8)
	return img

func city_loop() -> Image:
	## camada CIDADE LONGE (0,3x, laço de 640): silhuetas baixas, a caixa-d'água do bairro, a torre de TV com a luz de aviso
	## e a torre da igreja
	var img: Image = L.blank(CITY_W, 360)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1301
	var items := []
	var x := 0
	while x < CITY_W - 20:
		var w := rng.randi_range(16, 38)
		items.append([x, w, rng.randi_range(100, 152), rng.randi()])
		x += w + rng.randi_range(-4, 3)
	for ox in [-CITY_W, 0, CITY_W]:
		for it in items:
			var bx: int = it[0] + ox
			var w: int = it[1]
			var top: int = it[2]
			var r2 := RandomNumberGenerator.new()
			r2.seed = it[3]
			L.R(img, bx, top, w, WATER_Y0 - top, "ink")
			for yy in range(top + 1, WATER_Y0):
				for xx in range(bx + 1, bx + w - 1):
					P(img, xx, yy, rampc(["ink", "d1", "b0"], 1.0 + (0.4 if xx > bx + w - 4 else 0.0), xx, yy))
			L.R(img, bx + 1, top, w - 2, 1, "b1")
			for wy in range(top + 4, WATER_Y0 - 4, 5):
				for wx in range(bx + 3, bx + w - 3, 4):
					var q := r2.randf()
					if q < 0.13:
						L.R(img, wx, wy, 2, 2, "y0")
					elif q < 0.18:
						L.R(img, wx, wy, 2, 2, "b2")
		# a caixa-d'água
		var cx: int = 140 + ox
		for lx in [cx - 6, cx + 6]:
			L.line(img, lx, 150, lx + (2 if lx < cx else -2), 96, "d2")
		L.line(img, cx - 5, 130, cx + 5, 118, "d2")
		L.R(img, cx - 13, 84, 26, 13, "ink")
		for yy in range(85, 96):
			for xx in range(cx - 12, cx + 12):
				P(img, xx, yy, rampc(["d1", "st0", "st1"], 1.6 - (xx - cx + 12) * 0.05, xx, yy))
		# a torre de TV
		var tx: int = 430 + ox
		L.line(img, tx - 7, 150, tx, 70, "d2")
		L.line(img, tx + 7, 150, tx, 70, "d2")
		for k in range(76, 150, 9):
			var hw := int((k - 70) * 7.0 / 80.0)
			L.line(img, tx - hw, k, tx + hw, k + 6, "d2")
		P(img, tx, 68, "r2")
		P(img, tx, 67, "r1")
		# a torre da igreja
		var gx: int = 300 + ox
		L.R(img, gx - 6, 104, 12, 50, "ink")
		for yy in range(105, 154):
			L.R(img, gx - 5, yy, 10, 1, "d1")
		L.trap(img, 90, 104, gx, gx + 1, gx - 7, gx + 7, "ink")
		L.R(img, gx - 2, 110, 4, 6, "y0")
		L.R(img, gx, 84, 1, 6, "d2")
		L.R(img, gx - 2, 86, 5, 1, "d2")
	return img

func water_strip(f: int) -> Image:
	## camada ÁGUA (1x, junto das fachadas; 4 quadros): o reflexo das lojas e janelas, a marola e a esteira do casco
	var im: Image = L.blank(LOOP_W, WATER_Y1 - WATER_Y0)
	var ph := f * TAU / 4.0
	var B := LOOP_BASE
	for y in range(WATER_Y0, WATER_Y1):
		var d := float(y - B)
		for x in LOOP_W:
			var wob := int(round(sin(y * 0.8 + ph + x * 0.013) * (1.0 + d * 0.08)))
			var sy := 2 * B - y + int(round(sin(x * 0.21 + y * 1.3 + ph) * 1.2))
			var c: Color = LOOP_IMG.get_pixel(posmod(x + wob, LOOP_W), clampi(sy, 0, 359))
			if c.a == 0.0:
				c = L.C["b0"] if bayer(x, y) < 0.6 else L.C["d1"]
			c = L.shade(c, -1)
			var rip := sin(x * 0.11 - ph + y * 2.1) + sin(x * 0.037 + ph * 2.0 - y)
			if rip > 1.55 and posmod(y, 2) == 0:
				c = L.C["b2"]
			elif rip < -1.7 and posmod(y, 3) == 0:
				c = L.C["d1"]
			if y > 214 and hsh(posmod(x + f * 3, LOOP_W) / 5, y, 11) < 0.05:
				c = L.C["b3"]
			im.set_pixel(x, y - WATER_Y0, c)
	for x in LOOP_W:
		im.set_pixel(x, 0, L.C["b2"] if posmod(x + f, 3) else L.C["white"])
	return im

func viaduto() -> Image:
	## camada VIADUTO (1,2x, de vez em quando): o tabuleiro passa por cima (o navio passa por baixo, de mastaréus
	## abaixados), visto de baixo com as longarinas e as luminárias de sódio, a viga de borda, e o pilar na calçada de lá
	## (dentro da água, com a marca antiga de enchente e limo). A sombra do tabuleiro cai em pontilhado de ink.
	var im: Image = L.blank(VIAD_W, 360)
	var cx := VIAD_W / 2
	for y in range(92, 200):
		var t := float(y - 92) / 108.0
		var hw := lerpf(96.0, 40.0, t)
		for x in range(int(cx - hw), int(cx + hw)):
			if bayer(x, y) < 0.32 * (1.0 - t) + 0.06:
				P(im, x, y, "ink")
	for y in range(46, 86):
		var t := float(y - 46) / 40.0
		var hw := lerpf(VIAD_W / 2.0, 94.0, t)
		for x in range(int(cx - hw), int(cx + hw)):
			var u := (x - cx) / hw
			var c := rampc(["ink", "d1", "d2", "g0"], 1.1 + t * 0.8 - absf(u) * 0.4, x, y)
			if fposmod((u + 1.0) * 3.0, 1.0) < 0.07 + 0.05 * (1.0 - t):
				c = "ink"
			if fposmod(log(y - 30.0) * 9.0, 1.0) < 0.1:
				c = "d1"
			P(im, x, y, c)
	for y in range(46, 86):
		var t := float(y - 46) / 40.0
		var hw := lerpf(VIAD_W / 2.0, 94.0, t)
		P(im, int(cx - hw), y, "ink")
		P(im, int(cx + hw) - 1, y, "ink")
	L.R(im, cx - 96, 84, 192, 9, "ink")
	for y in range(85, 92):
		for x in range(cx - 95, cx + 95):
			P(im, x, y, rampc(["d2", "g0", "g1"], 1.5 - (y - 85) * 0.18, x, y))
	L.R(im, cx - 95, 85, 190, 1, "g2")
	for x in range(cx - 95, cx + 95, 6):
		P(im, x, 91, "d1")
	# o pilar com o capitel
	var px0 := cx - 13
	L.R(im, px0 - 5, 92, 36, 8, "ink")
	for y in range(93, 99):
		L.R(im, px0 - 4, y, 34, 1, "g0" if y > 94 else "g1")
	L.R(im, px0 - 1, 99, 28, 110, "ink")
	for y in range(99, 208):
		for x in range(px0, px0 + 26):
			var c := rampc(["d1", "d2", "g0", "g1"], 2.2 - (x - px0) * 0.07 + (0.3 if x < px0 + 3 else 0.0), x, y)
			if y > 186 and bayer(x, y) < (y - 186) / 18.0 * 0.8:
				c = "gr0" if c != "g1" else "gr1"
			if y == 176 and posmod(x, 3) != 0:
				c = "br1"
			P(im, x, y, c)
	for x in range(px0 - 4, px0 + 31):
		P(im, x, 206 + (1 if posmod(x, 3) == 0 else 0), "white" if posmod(x, 2) == 0 else "b3")
	P(im, px0 - 6, 207, "b3")
	P(im, px0 + 32, 207, "b3")
	# as luminárias de sódio embaixo do tabuleiro e o facho no pilar
	for lx in [cx - 64, cx, cx + 64]:
		L.R(im, lx - 4, 78, 9, 4, "ink")
		L.R(im, lx - 3, 80, 7, 2, "y1")
		P(im, lx, 81, "y2")
	warm(im, V(cx, 100), 10.0, 80.0, 0.6, 0.8)
	return im.get_region(Rect2i(0, VIAD_Y0, VIAD_W, VIAD_Y1 - VIAD_Y0))

func make_a3() -> void:
	# céu
	var ceu: Image = L.blank(640, 360)
	n_sky(ceu, NAV_MOON, WATER_Y1 + 2)
	vignette(ceu)
	hud(ceu)
	check_hud(ceu, "A3 nav_ceu")
	save_sheet("arena_naufragio_nav_ceu", CM + "arena_naufragio_nav_ceu.png", [ceu], 0.0, {"pos": [0, 0], "speed": 0.0,
		"note": "Fase 10c: A3 NAVEGANDO, camada 1 (a de trás, PARADA): o céu de madrugada com as estrelas e a lua, opaco, com a faixa do HUD em ink (y 0..45). Por cima vêm, nesta ordem: nav_cidade, nav_fachadas, nav_agua, nav_viaduto, nav_navio, nav_crowd_back, os lutadores, ropes_side, nav_crowd_front."})
	# cidade longe
	CITY_IMG = city_loop()
	var city: Image = CITY_IMG.get_region(Rect2i(0, CITY_TOP, CITY_W, WATER_Y0 - CITY_TOP))
	save_sheet("arena_naufragio_nav_cidade", CM + "arena_naufragio_nav_cidade.png", [city], 0.0, {"pos": [0, CITY_TOP], "speed": 0.3, "loop_w": CITY_W,
		"note": "Fase 10c: A3, camada 2: a CIDADE LONGE (silhuetas, caixa-d'água do bairro, torre de TV com a luz de aviso, torre da igreja), laço de 640 px que anda a 0,3 da velocidade das fachadas, da direita para a esquerda (x = -fmod(t*v*0,3, 640), desenhar 2 cópias lado a lado). Transparente no céu."})
	# fachadas
	LOOP_IMG = n_loop(true)
	var fach: Image = LOOP_IMG.get_region(Rect2i(0, LOOP_TOP, LOOP_W, LOOP_BASE + 1 - LOOP_TOP))
	save_sheet("arena_naufragio_nav_fachadas", CM + "arena_naufragio_nav_fachadas.png", [fach], 0.0, {"pos": [0, LOOP_TOP], "speed": 1.0, "loop_w": LOOP_W,
		"shops": {"PADARIA": [118, 256], "BOTECO": [386, 514], "GARAGEM": [740, 860], "farmacia": [1006, 1130]},
		"note": "Fase 10c: A3, camada 3: as FACHADAS da calçada de lá, de frente, alagadas até a soleira, em laço de 1280 px (anda a 1x; sugestão v = 24 px/s, um laço a cada ~53 s; desenhar 2 cópias lado a lado). Da esquerda para a direita: residencial com sacadas e caixa-d'água; a PADARIA (pães na prateleira, o padeiro no balcão); prédio art déco escalonado; o sobrado verde do BOTECO do Seu Amadeu (os fregueses não arredam pé); a torre de vidro; residencial com o varal na laje; a GARAGEM da escola, com o saco pendurado lá dentro e o OSMAR na janela de cima, de caneca, sem se mexer; o sobrado ocre com venezianas e floreiras; a farmácia de plantão com a cruz verde acesa; o prédio de tijolo com o outdoor do café. Gente de pijama nas janelas e sacadas, postes e árvores no meio-fio. Letreiros PADARIA, BOTECO, GARAGEM [ROT]. Nada aceso a menos de 60 px da emenda (fecha sem degrau)."})
	# água
	var wf := []
	for f in 4:
		wf.append(water_strip(f))
	save_sheet("arena_naufragio_nav_agua", CM + "arena_naufragio_nav_agua.png", wf, 6.0, {"pos": [0, WATER_Y0], "speed": 1.0, "loop_w": LOOP_W,
		"note": "Fase 10c: A3, camada 4: a ÁGUA da avenida (o rio de volta), 4 quadros em laço a 6 qps, laço de 1280 px que anda JUNTO com as fachadas (mesmo x), porque reflete elas: as vitrines acesas viram riscos quentes na água, a marola brilha e a esteira de espuma passa perto do casco. Opaca (a amurada cobre de y 218 para baixo; aparece entre os balaústres)."})
	# viaduto
	var vi := viaduto()
	save_sheet("arena_naufragio_nav_viaduto", CM + "arena_naufragio_nav_viaduto.png", [vi], 0.0, {"pos": [640, VIAD_Y0], "speed": 1.2,
		"pilar_x": [VIAD_W / 2 - 13, VIAD_W / 2 + 13],
		"note": "Fase 10c: A3, camada 5: o VIADUTO que passa por cima (aparece de vez em quando, ex.: a cada 2 laços das fachadas). Entra pela direita (x = 640) e sai pela esquerda (x = -280) a 1,2x a velocidade das fachadas (o pilar está no meio-fio, um pouco mais perto que as fachadas). O tabuleiro visto de baixo ocupa o alto da tela (y 46..92) com as luminárias de sódio; o pilar desce até a água (y ~206) com a marca da enchente antiga e limo; a sombra em pontilhado. Os MASTREUS PRECISAM ESTAR ABAIXADOS enquanto ele passa: troque o nav_navio para o quadro 1 quando o viaduto estiver a ~200 px de entrar (x < 840) e volte ao quadro 0 quando ele sair (x < -280). A fala 'abaixa o mastro!' entra na troca para o quadro 1 [ROT]."})
	# navio
	var up := ship_full({"wet": true})
	vignette(up)
	var rsame := ROPES_RAW
	var dn := ship_full({"wet": true, "down": true})
	vignette(dn)
	var diff := 0
	for y in range(ROPES_Y, ROPES_Y + ROPES_H):
		for x in 640:
			if rsame.get_pixel(x, y).a > 0.0 and up.get_pixel(x, y) != ROPES_LAYER.get_pixel(x, y - ROPES_Y):
				diff += 1
	CHECKS.append("A3 nav_navio: px das cordas diferentes do ropes_side = %d" % diff)
	var top_px := 0
	for im in [up, dn]:
		for y in 46:
			for x in 640:
				if (im as Image).get_pixel(x, y).a > 0.0:
					top_px += 1
	CHECKS.append("A3 nav_navio: px na faixa do HUD = %d" % top_px)
	save_sheet("arena_naufragio_nav_navio", CM + "arena_naufragio_nav_navio.png", [up, dn], 0.0, {"pos": [0, 0], "speed": 0.0,
		"anim": {"em_pe": [0], "abaixado": [1]},
		"note": "Fase 10c: A3, camada 6 (PARADA): o NAVIO navegando com o ringue no convés, transparente em cima da amurada (lá aparecem as camadas que andam). O mesmo ringue, a mesma luz dos lampiões e as mesmas cordas do A1 (o ropes_side e o crowd_front servem); o convés molhado. Quadro 0 = mastreus em pé (com a bandeira do capitão, âncora com ?, e a flâmula); quadro 1 = mastreus abaixados na dobradiça do cesto e vergas de cima arriadas, para passar debaixo do viaduto (a bandeira pende sem vento). Ver arena_naufragio_nav_viaduto para quando trocar."})
	# público
	var cb := []
	var cf := []
	for f in 2:
		var lay: Image = L.blank(640, 360)
		pombos(lay, f)
		cb.append(lay.get_region(Rect2i(0, CROWD_Y, 640, 100)))
		cf.append(n_front("nav", f).get_region(Rect2i(0, FRONT_Y, 640, 48)))
	check_layer(cf[0], "A3 nav_crowd_front q0 (meio)", 138, 502)
	check_layer(cf[1], "A3 nav_crowd_front q1 (meio)", 138, 502)
	save_sheet("arena_naufragio_nav_crowd_back", CM + "arena_naufragio_nav_crowd_back.png", cb, 3.0, {"pos": [0, CROWD_Y],
		"note": "Fase 10c: o público de trás quando a vizinhança não cabe na camada: só os 3 pombos de praça no corrimão da amurada, à direita (quadro 1 = bicam). Usar no rio_sobe, no A3 navegando e na vitória."})
	save_sheet("arena_naufragio_nav_crowd_front", CM + "arena_naufragio_nav_crowd_front.png", cf, 2.0, {"pos": [0, FRONT_Y],
		"note": "Fase 10c: a frente do convés navegando: igual ao arena_naufragio_crowd_front (lampião, rolo, barril, corrente, o menino espiando) com respingo de água por cima da amurada de cá e a madeira molhada brilhando; o respingo muda entre os 2 quadros. Laço a 2 qps. Nada no meio (x 138..502). Usar no rio_sobe (a partir do quadro 4) e no A3."})
	SCN["nav_ceu"] = ceu
	SCN["nav_up"] = up
	SCN["nav_dn"] = dn
	SCN["nav_cb"] = cb
	SCN["nav_cf"] = cf
	SCN["nav_w"] = wf
	SCN["nav_vi"] = vi
	SCN["a3"] = nav_snapshot(0, 999, false, true)
	SCN["a3b"] = nav_snapshot(560, 210, true, true)
	SCN["a3c"] = nav_snapshot(330, 999, false, false)

func nav_snapshot(off: int, viad_x: int, down: bool, chars: bool) -> Image:
	var im: Image = (SCN["nav_ceu"] as Image).duplicate()
	var co := int(off * 0.3)
	for xx in 640:
		var sx := posmod(co + xx, CITY_W)
		for yy in range(CITY_TOP, WATER_Y0):
			var c: Color = CITY_IMG.get_pixel(sx, yy)
			if c.a > 0.0:
				im.set_pixel(xx, yy, c)
	for xx in 640:
		var sx := posmod(off + xx, LOOP_W)
		for yy in range(LOOP_TOP, LOOP_BASE + 1):
			var c: Color = LOOP_IMG.get_pixel(sx, yy)
			if c.a > 0.0:
				im.set_pixel(xx, yy, c)
		var wi: Image = SCN["nav_w"][0]
		for yy in range(WATER_Y0, WATER_Y1):
			im.set_pixel(xx, yy, wi.get_pixel(sx, yy - WATER_Y0))
	if viad_x < 640:
		blit(im, SCN["nav_vi"], viad_x, VIAD_Y0)
	blit(im, SCN["nav_dn"] if down else SCN["nav_up"], 0, 0)
	return layered(im, SCN["nav_cb"][0], SCN["nav_cf"][0], chars, "guarda")

# ================================================================== A VITÓRIA: o navio estacionado na frente da padaria
func make_vitoria() -> void:
	## a vela caiu como um lençol e o vulto sumiu; a água desceu pelos bueiros e o navio assentou no asfalto, encostado no
	## meio-fio da padaria. Madrugada (o roxo do dia nascendo atrás dos prédios), tudo molhado
	LOOP_DRY = n_loop(false)
	var img: Image = L.blank(640, 360)
	n_sky(img, VIT_MOON, WATER_Y0 + 2, true)
	var co := 120
	for xx in 640:
		var sx := posmod(co + xx, CITY_W)
		for yy in range(CITY_TOP, WATER_Y0):
			var c: Color = CITY_IMG.get_pixel(sx, yy)
			if c.a > 0.0:
				img.set_pixel(xx, yy, c)
	var sh := -268
	for xx in 640:
		var sx := posmod(xx + sh, LOOP_W)
		for yy in range(LOOP_TOP, LOOP_BASE + 1):
			var c: Color = LOOP_DRY.get_pixel(sx, yy)
			if c.a > 0.0:
				img.set_pixel(xx, yy, c)
	var B := LOOP_BASE
	# a calçada molhada (as poças espelham as vitrines) e o meio-fio
	var ref: Image = img.duplicate()
	for y in range(B, 216):
		for x in 640:
			var c := rampc(["d1", "d2", "g0"], 1.3 + (hsh(x / 3, y, 81) - 0.5) * 0.6, x, y)
			if posmod(x + (y - B) * 2, 23) == 0:
				c = "d1"
			var pc: Color = L.C[c]
			if hsh(x / 10, (y - B) / 3, 83) < 0.5:
				var src: Color = ref.get_pixel(clampi(x + int(sin(y * 1.7) * 1.0), 0, 639), clampi(2 * B - y, 0, 359))
				if src.a > 0.0:
					pc = L.shade(src, -1)
					if pc == L.C.ink:
						pc = L.C.d1
			img.set_pixel(x, y, pc)
	L.R(img, 0, B, 640, 1, "g2")
	L.R(img, 0, 212, 640, 1, "g1")
	# pingos dos toldos
	for i in 30:
		var x := 382 + i * 5
		if x > 530:
			break
		P(img, x, B - 28 + (i * 7) % 20, "b3")
	# a vizinhança na calçada: o padeiro na porta com a bandeja, gente de pijama, a senhora com o saco de pão
	person(img, 452, 205, 18, "white", "y2", 0, 4)
	L.R(img, 438, 195, 12, 2, "ink")
	L.R(img, 439, 194, 10, 1, "st2")
	for k in 3:
		L.R(img, 440 + k * 3, 192, 2, 2, "br3")
	person(img, 404, 205, 16, "b1", "y0", 2, -1, "b3")
	person(img, 418, 206, 12, "r2", "y0", 1)
	person(img, 506, 205, 17, "p1", "y0", 0, 4)
	L.R(img, 512, 194, 6, 8, "ink")
	L.R(img, 513, 195, 4, 6, "cream")
	person(img, 548, 205, 16, "gr1", "y0", 0, -1, "", true)
	person(img, 590, 205, 17, "d2", "y0", 1, 0, "g1")
	person(img, 352, 205, 16, "cream", "y0", 0, -1, "br2")
	person(img, 200, 205, 16, "b2", "y0", 0)
	person(img, 236, 205, 15, "r1", "y0", 0, -1, "r2")
	person(img, 120, 205, 16, "br2", "y0", 2)
	var ship := ship_full({"wet": true, "draped": true})
	blit(img, ship, 0, 0)
	vignette(img)
	hud(img)
	check_hud(img, "vitória bg")
	save_sheet("arena_naufragio_vitoria_bg", CM + "arena_naufragio_vitoria_bg.png", [img], 0.0, {"pos": [0, 0],
		"note": "Fase 10c: o QUADRO FINAL da vitória do vulto (no lugar do _bg, depois do momento da vela): a vela grande soltou da verga do mastro de ré, caiu por cima do navio e ficou pendurada no cabo dos lampiões como um LENÇOL NO VARAL (remendos, a marca do capitão desbotada, o lampião aceso por trás esquentando o pano, a bainha pingando); o vulto sumiu. A água desceu pelos bueiros e o navio assentou no asfalto ENCOSTADO NA CALÇADA DA PADARIA: atrás da amurada, a PADARIA acesa com o padeiro na porta segurando a bandeja, a vizinhança de pijama na calçada molhada (as poças espelham as vitrines), o boteco à direita, a farmácia à esquerda; madrugada, o roxo do dia nascendo atrás dos prédios. Mesmo ringue e cordas (ropes_side); por cima: nav_crowd_back (pombos) e crowd_front (o seco do A1). O capitão sentado ('isso aqui é terra firme?' [ROT]) é do Artista de Personagens."})
	SCN["vit"] = layered(img, SCN["nav_cb"][0], META_frame("arena_naufragio_crowd_front", 0), false, "")

func META_frame(id: String, i: int) -> Image:
	return F[id][i]

# ------------------------------------------------------------------ o NAUFRÁGIO (silhueta de marcação, só na prancha)
func naufragio(pose: String) -> Image:
	var im: Image = L.blank(150, 162)
	var swing := pose == "golpe"
	if swing:
		anchor(im, V(118, 18), 1.1, -2.4, "g1")
		curve(im, [V(98, 56), V(108, 40), V(114, 26)], "g0")
	else:
		anchor(im, V(112, 116), 1.0, 0.25, "g1")
		curve(im, [V(98, 92), V(104, 104), V(110, 112)], "g0")
	cap(im, V(78, 110), V(86, 152), 6.0, "g1")
	L.ellipse(im, 84.0, 155.0, 10.0, 3.5, "g1")
	for y in range(84, 138):
		var t := float(y - 84) / 54.0
		L.R(im, int(lerpf(66, 64, t)), y, int(lerpf(96, 108, t)) - int(lerpf(66, 64, t)), 1, "g1")
	cap(im, V(86, 70), V(94, 86), 7.0, "g1")
	cap(im, V(94, 86), V(98, 94), 6.0, "g1")
	L.ellipse(im, 72.0, 82.0, 25.0, 27.0, "g2")
	L.ellipse(im, 78.0, 66.0, 20.0, 15.0, "g2")
	cap(im, V(62, 104), V(52, 128), 8.0, "g2")
	cap(im, V(52, 128), V(56, 150), 6.5, "g2")
	L.ellipse(im, 48.0, 155.0, 12.0, 3.5, "g2")
	L.ellipse(im, 56.0, 50.0, 13.0, 12.0, "g2")
	cap(im, V(48, 60), V(44, 76), 4.0, "g2")
	cap(im, V(56, 62), V(54, 78), 4.0, "g2")
	for y in range(26, 42):
		var hw := lerpf(10.0, 22.0, float(y - 26) / 16.0)
		L.R(im, int(58 - hw), y, int(hw * 2), 1, "g1")
	cap(im, V(32, 40), V(84, 40), 2.5, "g1")
	cap(im, V(60, 70), V(46, 88), 8.0, "g2")
	cap(im, V(46, 88), V(32, 80), 7.0, "g2")
	L.ellipse(im, 28.0, 79.0, 8.0, 7.0, "g3")
	vol_shade(im)
	L.R(im, 46, 46, 7, 4, "ink")
	P(im, 49, 47, "white")
	return outline_layer(im)

func layered(bg: Image, cb: Image, cf: Image, chars: bool, pose: String) -> Image:
	var im: Image = bg.duplicate()
	blit(im, cb, 0, CROWD_Y)
	if chars:
		for c in [[296, 18], [352, 24]]:
			for yy in range(316, 321):
				for xx in range(c[0] - c[1], c[0] + c[1] + 1):
					if Vector2((xx - c[0]) / float(c[1]), (yy - 318) / 2.5).length() <= 1.0 and (xx + yy) % 2 == 0:
						shd(im, xx, yy, -2)
		blit(im, PLAYER, 296 - 56, 318 - 98)
		blit(im, naufragio(pose), 352 - 70, 318 - 156)
	blit(im, ROPES_LAYER, 0, ROPES_Y)
	blit(im, cf, 0, FRONT_Y)
	return im

# ------------------------------------------------------------------ verificações
func check_hud(img: Image, nome: String) -> void:
	var bad := 0
	for y in 46:
		for x in 640:
			if not img.get_pixel(x, y).is_equal_approx(L.C.ink):
				bad += 1
	CHECKS.append("%s: faixa do HUD (y 0..45) px fora do ink = %d" % [nome, bad])

func check_layer(im: Image, nome: String, x0: int, x1: int) -> void:
	var bad := 0
	for y in im.get_height():
		for x in range(x0, x1 + 1):
			if im.get_pixel(x, y).a > 0.0:
				bad += 1
	CHECKS.append("%s: px em x %d..%d = %d" % [nome, x0, x1, bad])

# ================================================================== PRANCHA
func titulo(im: Image, s: String, x: int, y: int) -> void:
	L.text(im, s, x, y, "y1", 2, "ink")

func sub(im: Image, s: String, x: int, y: int) -> void:
	L.text(im, s, x, y, "y0", 1)

func nota(im: Image, s: String, x: int, y: int) -> void:
	L.text(im, s, x, y, "g3", 1)

func notas(im: Image, y: int, ls: Array) -> int:
	for i in ls.size():
		nota(im, ls[i], 14, y + i * 11)
	return y + ls.size() * 11 + 14

func pair(im: Image, y: int, a: Image, la: String, b: Image, lb: String) -> int:
	var X2 := 14 + 640 + 16
	sub(im, la, 14, y)
	sub(im, lb, X2, y)
	blit(im, a, 14, y + 12)
	blit(im, b, X2, y + 12)
	return y + 12 + 360 + 10

func prancha() -> void:
	var W := 1324
	var im: Image = L.blank(W, 6000)
	im.fill(L.C.d1)
	titulo(im, "10C - ARENA DO CAPITÃO NAUFRÁGIO: A AVENIDA VIRA RIO (ARTE FINAL, PLACEHOLDER)", 14, 10)
	nota(im, "GERADO POR CÓDIGO (tools/art/make_arte_fase10c.gd), SÓ A PALETA DE 45, SEM ALFA PARCIAL NEM MODULATE. GRAVADO EM assets/sprites/chave_mundial/arena_naufragio_*. CONTRATO: HUD Y 0..45 INK,", 14, 32)
	nota(im, "CHÃO LIVRE 200..440 SEM CORDA, PÚBLICO DA FRENTE 0 PX EM 138..502, MESMAS POSIÇÕES DAS ARENAS. O LUTADOR É O SPRITE DO JOGO; O NAUFRÁGIO É SILHUETA DE MARCAÇÃO (O DE VERDADE É DO ARTISTA).", 14, 42)
	var y := 62
	y = pair(im, y, SCN["a1"], "A1. ARENA PARADA (TODAS AS CAMADAS + LUTADORES): O CONVÉS, A AVENIDA ATÉ O HORIZONTE, O SEMÁFORO PISCANDO", SCN["a1_q1"], "A1, QUADRO 1 DO PÚBLICO (ACENAM, POMBOS BICAM, O MENINO ESPIA), SEM LUTADORES")
	sub(im, "A2. O MOMENTO (arena_naufragio_rio_sobe, 8 QUADROS, AQUI EM 1/2): VERDE, TAMPAS PULAM, BUEIROS CUSPEM, ESPELHO, CALÇADA ALAGA E A 1ª AMARRA ESTOURA, BOIA E A 2ª ESTOURA, BOIANDO, A VIRADA", 14, y)
	y += 12
	var fr: Array = SCN["a2"]
	for i in fr.size():
		var hx := 14 + (i % 4) * 328
		var hy := y + (i / 4) * 188
		blit(im, half(fr[i]), hx, hy)
		L.text(im, str(i), hx + 4, hy + 4, "y1", 1, "ink")
	y += 2 * 188 + 6
	y = pair(im, y, SCN["a3"], "A3. NAVEGANDO (5 CAMADAS + NAVIO): GARAGEM COM O OSMAR NA JANELA PASSANDO", SCN["a3b"], "A3. O VIADUTO PASSANDO POR CIMA: MASTREUS ABAIXADOS (QUADRO 1 DO NAVIO), BANDEIRA SEM VENTO")
	y = pair(im, y, SCN["a3c"], "A3. OUTRO PONTO DO LAÇO: PADARIA E BOTECO", SCN["vit"], "VITÓRIA: A VELA VIRA LENÇOL NO VARAL, O NAVIO ESTACIONADO NA FRENTE DA PADARIA")
	# zooms 2x
	var X2 := 14 + 640 + 16
	sub(im, "A1 EM 2X: O PÓRTICO, O SULCO, OS BUEIROS, OS PRÉDIOS (TORRE DE VIDRO, DÉCO, SOBRADO), O OUTDOOR E A CRUZ", 14, y)
	sub(im, "A2 Q5 EM 2X: O ESPELHO, A AMARRA ESTOURANDO, A VIZINHANÇA COM ÁGUA PELA CANELA", X2, y)
	blit(im, scaled((SCN["a1_bg"] as Image).get_region(Rect2i(160, 60, 320, 180)), 2), 14, y + 12)
	blit(im, scaled((fr[5] as Image).get_region(Rect2i(300, 100, 320, 180)), 2), X2, y + 12)
	y += 12 + 360 + 10
	sub(im, "A3 EM 2X: A GARAGEM, O OSMAR NA JANELA, A ÁGUA ENTRANDO, O MASTRO E A BANDEIRA", 14, y)
	sub(im, "VITÓRIA EM 2X: O LENÇOL ACESO POR DENTRO PELO LAMPIÃO, A PADARIA, O PADEIRO COM A BANDEJA", X2, y)
	blit(im, scaled((SCN["a3"] as Image).get_region(Rect2i(320, 46, 320, 180)), 2), 14, y + 12)
	blit(im, scaled((SCN["vit"] as Image).get_region(Rect2i(200, 60, 320, 180)), 2), X2, y + 12)
	y += 12 + 360 + 10
	# as camadas do A3
	sub(im, "CAMADA arena_naufragio_nav_fachadas (LAÇO DE 1280 PX, 1X) COM A ÁGUA (QUADRO 0) EMBAIXO", 14, y)
	y += 12
	var strip: Image = L.blank(LOOP_W, WATER_Y1 - LOOP_TOP)
	strip.fill(L.C.b0)
	blit(strip, LOOP_IMG.get_region(Rect2i(0, LOOP_TOP, LOOP_W, LOOP_BASE + 1 - LOOP_TOP)), 0, 0)
	blit(strip, SCN["nav_w"][0], 0, WATER_Y0 - LOOP_TOP)
	blit(im, strip, 14, y)
	y += strip.get_height() + 14
	sub(im, "CAMADA arena_naufragio_nav_cidade (LAÇO 640, 0,3X)", 14, y)
	sub(im, "CAMADA arena_naufragio_nav_viaduto (1,2X) E OS 4 QUADROS DA ÁGUA (RECORTE)", X2, y)
	y += 12
	var cs: Image = L.blank(640, WATER_Y0 - CITY_TOP)
	cs.fill(L.C.b0)
	blit(cs, CITY_IMG.get_region(Rect2i(0, CITY_TOP, CITY_W, WATER_Y0 - CITY_TOP)), 0, 0)
	blit(im, cs, 14, y)
	var vs: Image = L.blank(VIAD_W, VIAD_Y1 - VIAD_Y0)
	vs.fill(L.C.b0)
	blit(vs, SCN["nav_vi"], 0, 0)
	blit(im, vs, X2, y)
	for f in 4:
		blit(im, (SCN["nav_w"][f] as Image).get_region(Rect2i(110, 0, 160, WATER_Y1 - WATER_Y0)), X2 + VIAD_W + 10 + (f % 2) * 170, y + (f / 2) * 40)
	y += maxi(cs.get_height(), vs.get_height()) + 14
	y = notas(im, y, [
		"A1: O RINGUE NO CONVÉS ENTRE OS 2 MASTROS (LONA DE VELA COM A ROSA DOS VENTOS, CABEÇOS AMARRADOS, CORDAS DE TRÁS NO CABRESTANTE, CABOS DE REFORÇO AOS MASTROS, 3 LAMPIÕES NO CABO DO CESTO).",
		"   A AMURADA AGORA TEM A ESCALA CERTA: PARTE FECHADA + BALAUSTRADA ABERTA (A VIZINHANÇA DAS CALÇADAS APARECE ENTRE OS BALAÚSTRES). AS AMARRAS SAEM DOS CUNHOS NO CORRIMÃO PARA OS POSTES.",
		"   A AVENIDA: SULCO DO CASCO, FAIXA ENTRANDO POR BAIXO, BUEIROS EM FILEIRA, ÁRVORES, PRÉDIOS VARIADOS (SOBRADO, SACADAS, COMERCIAL, VIDRO, DÉCO), CAIXAS-D'ÁGUA, ANTENAS, OUTDOOR DO CAFÉ, FARMÁCIA.",
		"A2: A ÁGUA SOBE DAS SARJETAS PARA O MEIO; O ESPELHO REFLETE CADA PRÉDIO EM VOLTA DA PRÓPRIA BASE; AS AMARRAS ESTOURAM UMA A UMA; O MUNDO INCLINA (O NAVIO BOIOU); A ONDA DA VIRADA FAZ O CORTE PARA O A3.",
		"A3: CAMADAS DE TRÁS PARA A FRENTE: CÉU PARADO / CIDADE 0,3X / FACHADAS 1X / ÁGUA 1X (4Q) / VIADUTO 1,2X / NAVIO PARADO (2Q). A LUZ DOS LAMPIÕES FICA NO NAVIO (NÃO ACENDE OS PRÉDIOS).",
		"VITÓRIA: A VELA DO MASTRO DE RÉ (A VERGA FICOU NUA, RIZES SOLTOS) PENDURADA NO CABO COMO LENÇOL; O NAVIO ENCOSTADO NA CALÇADA DA PADARIA; MADRUGADA; TUDO MOLHADO.",
		"PEDE ARTISTA HUMANO NA VERSÃO FINAL: O OSMAR NA JANELA (AQUI 12X14 PX), A ÁGUA DOS BUEIROS EM MAIS QUADROS, A VELA CAINDO (A ANIMAÇÃO ENTRE O A3 E A VITÓRIA), OS PRÉDIOS DESENHADOS À MÃO,",
		"A AMARRA ESTOURANDO E O VIADUTO COM MAIS DETALHE. LETREIROS [ROT]: PADARIA, BOTECO, GARAGEM, ZONA PORTUÁRIA 38 KM.",
	])
	var out: Image = im.get_region(Rect2i(0, 0, W, y))
	out.save_png(MOCK + "fase10c_pecas.png")
	print("prancha: ", W, "x", y)
