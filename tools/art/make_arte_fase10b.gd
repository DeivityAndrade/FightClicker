extends SceneTree
## Fase 10b (Diretor de Arte): MOCKUP das CENAS dos 2 chefes candidatos (docs/fases/fase10b-propostas.md), para o dono
## escolher. Só mockup: NÃO grava nada em assets/ nem no manifest. Gera docs/arte/mockups/fase10b_cenas.png.
##   A  CORNÉLIO (2 fases, no Circo Lua Torta): fase 1 com as camadas reais da 10a / a lona sobe e a Lua Torta acende /
##      fase 2 no mesmo picadeiro sem a lona (mastros de pé, estais, cordas soltas, trailers, cidade, a lua falsa
##      presa num cacho de balões amarrado no caminhão).
##   B  O VISITANTE (campo de várzea do Brejo F.C.): os postes apagam em onda e o disco pinta o círculo / a arena.
## Mesmo contrato das arenas (HUD y 0..45 só ink, lona y 262..342, chão livre x 200..440, pés em y 318, frente fora de
## x 138..502), só a paleta de 45, sem alfa parcial nem modulate. Lutadores: o vulto real (fight_player_idle_disc) e o
## Magno real; o coelho lutador e o Visitante são SILHUETAS de marcação (o Artista de Personagens faz os de verdade).
## Rodar headless de uma pasta temporária com project.godot vazio:
##   godot --headless --path <tmp_vazio> --script <repo>/tools/art/make_arte_fase10b.gd -- <repo>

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
const PIC_C := Vector2(320, 300)
const PIC_RX := 380.0
const PIC_RY := 62.0
const COELHO_CHAIR_X := 582
const COELHO_FLOOR := 336
const SP := "assets/sprites/"
const LUA := Vector2(522, 100)
const HOR_A := 160

var R := ""
var L
var CHECKS: Array = []
var ORIG: Image
var CB: Array = []
var FRONT: Array = []
var ROPES: Image
var LUZ: Image
var RABBIT_SIT: Image
var PLAYER: Image
var MAGNO: Image

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	R = args[0].replace("\\", "/").trim_suffix("/") + "/"
	L = load(R + "tools/art/pixel_lib.gd").new()
	var cm := R + SP + "chave_mundial/arena_noite_mundial_"
	ORIG = load_png(cm + "bg.png")
	var cbs := load_png(cm + "crowd_back.png")
	var fs := load_png(cm + "crowd_front.png")
	for f in 2:
		CB.append(cbs.get_region(Rect2i(640 * f, 0, 640, 100)))
		FRONT.append(fs.get_region(Rect2i(640 * f, 0, 640, 48)))
	ROPES = load_png(cm + "ropes_side.png")
	LUZ = load_png(cm + "luzes.png").get_region(Rect2i(0, 0, 132, 122))
	RABBIT_SIT = load_png(R + SP + "opponents/night_w1/night_w1_rabbit.png").get_region(Rect2i(0, 0, 32, 56))
	PLAYER = load_png(R + SP + "fight/fight_player_idle_disc.png").get_region(Rect2i(0, 0, 112, 104))
	MAGNO = load_png(R + SP + "opponents/night_w1/night_w1_idle.png").get_region(Rect2i(0, 0, 128, 136))
	var a1 := a_fase1()
	var a2 := a_momento()
	var a3 := a_fase2()
	var b1 := b_momento()
	var b2 := b_arena()
	for q in [[a1, "A fase 1"], [a2, "A momento"], [a3, "A fase 2"], [b1, "B momento"], [b2, "B arena"]]:
		check_hud(q[0], q[1])
		check_pal(q[0], q[1])
	prancha(a1, a2, a3, b1, b2)
	for c in CHECKS:
		print(c)
	quit()

# ================================================================== util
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

func shd(im: Image, x: int, y: int, n: int) -> void:
	if x < 0 or y < 0 or x >= im.get_width() or y >= im.get_height():
		return
	var c := im.get_pixel(x, y)
	if c.a > 0.0:
		im.set_pixel(x, y, L.shade(c, n))

func kf(y: float) -> float:
	return (y - VPY) / (CANVAS_BOT - VPY)

func x_at(xb: float, y: float) -> float:
	return 320.0 + (xb - 320.0) * kf(y)

func clear_rect(im: Image, r: Rect2i) -> void:
	var rr := r.intersection(Rect2i(Vector2i.ZERO, im.get_size()))
	if rr.has_area():
		im.fill_rect(rr, Color(0, 0, 0, 0))

func cap(img: Image, a: Vector2, b: Vector2, r: float, c) -> void:
	var n := int(a.distance_to(b)) + 1
	for i in n + 1:
		var p := a.lerp(b, float(i) / n)
		L.ellipse(img, p.x, p.y, r, r, c)

func curve(img: Image, pts: Array, c, mask := Callable()) -> void:
	## polilinha de pontos (Vector2); mask(x,y) -> bool decide se pinta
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
	## volume simples: borda de cima/esquerda (luz da frente-alto) sobe 1, borda de baixo/direita desce 1
	var ref: Image = src.duplicate()
	for y in src.get_height():
		for x in src.get_width():
			var c := ref.get_pixel(x, y)
			if c.a == 0.0 or c == L.C.ink:
				continue
			var up := y == 0 or ref.get_pixel(x, y - 1).a == 0.0
			var lf := x == 0 or ref.get_pixel(x - 1, y).a == 0.0
			var dn := y == src.get_height() - 1 or ref.get_pixel(x, y + 1).a == 0.0
			var rt := x == src.get_width() - 1 or ref.get_pixel(x + 1, y).a == 0.0
			if up or (lf and bayer(x, y) < 0.6):
				src.set_pixel(x, y, L.shade(c, 1))
			elif dn or rt:
				src.set_pixel(x, y, L.shade(c, -1))

func pic_back(x: float, rx := PIC_RX, ry := PIC_RY) -> float:
	var u := clampf((x - PIC_C.x) / rx, -1.0, 1.0)
	return PIC_C.y - ry * sqrt(1.0 - u * u)

func row_y(k: int, x: float) -> float:
	var rx := 400.0 + (8 - k) * 24.0
	var ry := rx * PIC_RY / PIC_RX
	var u := clampf((x - 320.0) / rx, -1.0, 1.0)
	return 218.0 - (8 - k) * 7.0 + ry * (1.0 - sqrt(1.0 - u * u))

func glow(img: Image, c: Vector2, r0: float, r1: float, k: float, ysq := 1.0) -> void:
	## halo: sobe 1 degrau na rampa com pontilhado (2 degraus perto do centro)
	for y in range(maxi(46, int(c.y - r1 / ysq)), mini(360, int(c.y + r1 / ysq) + 1)):
		for x in range(maxi(0, int(c.x - r1)), mini(640, int(c.x + r1) + 1)):
			var d := Vector2(x - c.x, (y - c.y) * ysq).length()
			if d < r0 or d > r1:
				continue
			var t := 1.0 - (d - r0) / (r1 - r0)
			if bayer(x, y) < k * t:
				shd(img, x, y, 2 if t > 0.75 and bayer(x, y) < 0.5 else 1)

func beam(img: Image, a: Vector2, b: Vector2, w0: float, w1: float, k: float, mask := Callable()) -> void:
	var ax := b - a
	var ln := ax.length()
	var dir := ax / ln
	var nrm := Vector2(-dir.y, dir.x)
	for y in range(maxi(46, int(minf(a.y, b.y) - w1)), mini(360, int(maxf(a.y, b.y) + w1))):
		for x in range(maxi(0, int(minf(a.x, b.x) - w1)), mini(640, int(maxf(a.x, b.x) + w1))):
			if mask.is_valid() and not mask.call(x, y):
				continue
			var v := Vector2(x, y) - a
			var t := v.dot(dir) / ln
			if t < 0.0 or t > 1.0:
				continue
			var d := absf(v.dot(nrm)) / lerpf(w0, w1, t)
			if d < 1.0 and bayer(x, y) < k * (1.0 - d * d) * (1.0 - t * 0.35):
				shd(img, x, y, 1)

func beam_tint(img: Image, a: Vector2, b: Vector2, w0: float, w1: float, k: float, map: Dictionary) -> void:
	## facho colorido: troca os escuros por cores da rampa do facho (verde dos refletores, azul do disco)
	var ax := b - a
	var ln := ax.length()
	var dir := ax / ln
	var nrm := Vector2(-dir.y, dir.x)
	for y in range(maxi(46, int(minf(a.y, b.y) - w1)), mini(360, int(maxf(a.y, b.y) + w1))):
		for x in range(maxi(0, int(minf(a.x, b.x) - w1)), mini(640, int(maxf(a.x, b.x) + w1))):
			var v := Vector2(x, y) - a
			var t := v.dot(dir) / ln
			if t < 0.0 or t > 1.0:
				continue
			var d := absf(v.dot(nrm)) / lerpf(w0, w1, t)
			if d < 1.0 and bayer(x, y) < k * (1.0 - d) * (1.0 - t * 0.4):
				var c: Color = img.get_pixel(x, y)
				for key in map:
					if c == L.C[key]:
						P(img, x, y, map[key])
						break

func check_hud(img: Image, nome: String) -> void:
	var bad := 0
	for y in 46:
		for x in 640:
			if not img.get_pixel(x, y).is_equal_approx(L.C.ink):
				bad += 1
	CHECKS.append("%s: faixa do HUD (y 0..45) px fora do ink = %d" % [nome, bad])

func check_pal(img: Image, nome: String) -> void:
	var ok := {}
	for k in L.PAL_HEX:
		ok[(L.C[k] as Color).to_html(false)] = true
	var n := 0
	for y in img.get_height():
		for x in img.get_width():
			var c: Color = img.get_pixel(x, y)
			if c.a > 0.0 and (c.a < 1.0 or not ok.has(c.to_html(false))):
				n += 1
	CHECKS.append("%s: px fora da paleta ou com alfa parcial = %d" % [nome, n])

func check_front(im: Image, nome: String) -> void:
	var bad := 0
	for y in im.get_height():
		for x in range(138, 503):
			if im.get_pixel(x, y).a > 0.0:
				bad += 1
	CHECKS.append("%s: px no meio (x 138..502) = %d" % [nome, bad])

func check_ropes(im: Image, nome: String) -> void:
	var bad := 0
	for y in im.get_height():
		for x in range(200, 441):
			if im.get_pixel(x, y).a > 0.0:
				bad += 1
	CHECKS.append("%s: px no chão livre (x 200..440) = %d" % [nome, bad])

func feet_shadow(im: Image, c: int) -> void:
	for yy in range(316, 321):
		for xx in range(c - 18, c + 19):
			if Vector2((xx - c) / 18.0, (yy - 318) / 2.5).length() <= 1.0 and (xx + yy) % 2 == 0:
				shd(im, xx, yy, -2)

func stars(img: Image, seed_: int, y0: int, y1: int, n: int, avoid: Vector2, ar: float) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	for i in n:
		var x := rng.randi_range(0, 639)
		var y := rng.randi_range(y0, y1)
		if Vector2(x, y).distance_to(avoid) < ar:
			continue
		P(img, x, y, "white" if i % 9 == 0 else ("g3" if i % 3 == 0 else "g1"))
		if i % 23 == 0:
			for d in [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]:
				P(img, x + d.x, y + d.y, "g1")

# ================================================================== A. CORNÉLIO
## Fase 1 = as camadas reais da 10a montadas na ordem do jogo, com o Magno e o coelho na cadeira.
func a_fase1() -> Image:
	var im: Image = ORIG.duplicate()
	blit(im, LUZ, 254, 110)
	blit(im, CB[0], 0, CROWD_Y)
	blit(im, RABBIT_SIT, COELHO_CHAIR_X + 8 - 16, COELHO_FLOOR - 52)
	feet_shadow(im, 296)
	feet_shadow(im, 346)
	blit(im, PLAYER, 296 - 56, 318 - 98)
	blit(im, MAGNO, 346 - 64, 318 - 130)
	blit(im, ROPES, 0, ROPES_Y)
	blit(im, FRONT[0], 0, FRONT_Y)
	return im

func cut_a(x: int) -> int:
	## onde o fundo original (arquibancada, picadeiro, ringue) continua valendo: do corrimão do alto da arquibancada
	## para baixo; no corredor da entrada dos artistas, só do picadeiro para baixo
	if x > 268 and x < 372:
		return 243
	return int(round(row_y(0, x))) - 7

func a_sky(img: Image, moon_k: float) -> void:
	L.R(img, 0, 0, 640, 360, "ink")
	for y in range(46, HOR_A + 1):
		for x in 640:
			var t := float(y - 46) / float(HOR_A - 46)
			P(img, x, y, rampc(["ink", "d1", "b0"], t * 1.9 + 0.05, x, y))
	stars(img, 1001, 48, 150, 260, LUA, 46.0)
	if moon_k > 0.0:
		glow(img, LUA, 22.0, 96.0, 0.55 * moon_k, 1.15)

func far_lona(img: Image, cx: int, cy: int) -> void:
	## a lona do circo, pequena e amassada, indo embora no vento (gomos vermelho/creme e a sanefa com friso)
	for y in range(cy - 12, cy + 12):
		for x in range(cx - 26, cx + 27):
			var u := float(x - cx) / 26.0
			var top := cy - 10 + int(4.0 * u * u) + int(2.0 * sin(x * 0.7))
			var bot := cy + 6 - int(3.0 * absf(u)) + int(2.0 * sin(x * 0.5 + 1.0))
			if y < top or y > bot:
				continue
			var stripe := posmod(int((x - cx) * 0.33 + (y - cy) * 0.15), 2) == 0
			var lv := 0.6 + float(y - top) / 14.0
			var c := rampc(["ink", "r0", "r1"], lv, x, y) if stripe else rampc(["ink", "d1", "g0"], lv, x, y)
			if y == top:
				c = "ink"
			if y == bot:
				c = "y0" if x % 2 == 0 else "ink"
			P(img, x, y, c)
	for rx in [cx - 20, cx - 4, cx + 14]:
		curve(img, sag_pts(V(rx, cy + 5), V(rx + 6, cy + 22), -3.0, 10), "g0")

func city(img: Image) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1077
	var x := 0
	while x < 640:
		var w := rng.randi_range(9, 26)
		var h := rng.randi_range(6, 30)
		if x > 230 and x < 300:
			h = rng.randi_range(4, 12)
		var top := HOR_A - h
		L.R(img, x, top, w, h, "ink")
		L.R(img, x + 1, top + 1, w - 2, h - 1, "d1")
		L.R(img, x + 1, top, w - 2, 1, "d2")
		for wy in range(top + 3, HOR_A - 2, 4):
			for wx in range(x + 2, x + w - 2, 3):
				var r := rng.randf()
				if r < 0.13:
					P(img, wx, wy, "y0")
				elif r < 0.17:
					P(img, wx, wy, "b1")
		x += w + rng.randi_range(0, 4)
	# o viaduto (esquerda), com a fileira de luz
	L.R(img, 0, 140, 236, 5, "ink")
	L.R(img, 0, 141, 236, 1, "g0")
	L.R(img, 0, 142, 236, 2, "d2")
	for px in range(8, 232, 34):
		L.R(img, px, 145, 5, HOR_A - 145, "ink")
		L.R(img, px + 1, 145, 3, HOR_A - 145, "d1")
	for lx in range(4, 236, 12):
		P(img, lx, 139, "y1")
		P(img, lx, 138, "g0")
	# a caixa-d'água do bairro em pé nas pernas de ferro
	for lx in [146, 166]:
		L.line(img, lx, HOR_A, lx + (4 if lx < 150 else -4), 122, "d2")
	L.line(img, 148, 140, 164, 130, "d1")
	L.line(img, 148, 130, 164, 140, "d1")
	L.ellipse(img, 156.5, 120.5, 14.0, 4.0, "ink")
	L.R(img, 142, 106, 30, 15, "ink")
	for yy in range(107, 121):
		for xx in range(143, 171):
			P(img, xx, yy, rampc(["d1", "st0", "st1"], 1.4 - (xx - 143) * 0.06 + (0.3 if yy < 109 else 0.0), xx, yy))
	L.ellipse(img, 156.5, 106.5, 14.0, 3.0, "st1")
	L.R(img, 143, 113, 28, 1, "d1")
	P(img, 156, 101, "r2")   # luz de aviso

func ground_a(img: Image) -> void:
	## o terreno baldio onde o circo armou: terra batida, mato, marca de pneu
	for y in range(HOR_A, 260):
		for x in 640:
			var t := float(y - HOR_A) / 100.0
			var c := rampc(["ink", "d1", "br0"], 0.4 + t * 1.6 + (hsh(x / 3, y, 5) - 0.5) * 0.5, x, y)
			if hsh(x, y / 2, 8) > 0.93 and y > HOR_A + 3:
				c = "gr0"
			P(img, x, y, c)
	for x in 640:
		P(img, x, HOR_A, "d1")

func trailer(img: Image, x: int, bot: int, w: int, h: int, body: Array, door_x: int, door_open: bool) -> void:
	## trailer antigo do circo: teto arredondado, faixa pintada, janelas acesas, rodas apoiadas na terra
	var top := bot - h
	L.R(img, x, top + 2, w, h - 4, "ink")
	L.R(img, x + 2, top, w - 4, h - 2, "ink")
	for yy in range(top + 1, bot - 3):
		for xx in range(x + 1, x + w - 1):
			if (yy == top + 1 or yy == top + 2) and (xx < x + 3 - (yy - top - 1) or xx > x + w - 4 + (yy - top - 1)):
				continue
			var lv := 1.6 - float(yy - top) / h * 0.8 + (0.6 if yy == top + 1 else 0.0)
			P(img, xx, yy, rampc(body, lv, xx, yy))
	L.R(img, x + 1, top + h / 2, w - 2, 2, "r1")
	# janelas acesas com cortininha
	for wx in range(x + 5, x + w - 8, 12):
		if door_x >= 0 and wx + 6 > door_x and wx < door_x + 7:
			continue
		L.R(img, wx - 1, top + 4, 8, 6, "ink")
		L.R(img, wx, top + 5, 6, 4, "y1")
		L.R(img, wx, top + 5, 6, 1, "y0")
		P(img, wx, top + 6, "r1")
		P(img, wx + 5, top + 6, "r1")
	if door_x >= 0:
		L.R(img, door_x - 1, top + 3, 9, bot - top - 6, "ink")
		if door_open:
			for yy in range(top + 4, bot - 3):
				for xx in range(door_x, door_x + 7):
					P(img, xx, yy, rampc(["br2", "y0", "y1"], 1.6 - absf(xx - door_x - 3) * 0.3, xx, yy))
			L.R(img, door_x - 4, top + 4, 3, bot - top - 7, "g1")   # a porta aberta para fora
		else:
			L.R(img, door_x, top + 4, 7, bot - top - 7, body[1])
	# rodas e o calço
	for wx in [x + 6, x + w - 12]:
		L.ellipse(img, wx + 3.5, bot - 2.5, 3.5, 3.5, "ink")
		P(img, wx + 3, bot - 3, "g0")
	L.R(img, x - 4, bot - 5, 5, 1, "g0")   # engate apoiado
	L.R(img, x - 5, bot - 5, 1, 5, "g0")
	for xx in range(x - 2, x + w + 2):
		if bayer(xx, bot) < 0.7:
			shd(img, xx, bot, -1)

func truck(img: Image, x: int, bot: int) -> void:
	## o caminhão do circo com o nome pintado no baú; o cabo da Lua Torta está amarrado no gancho do teto
	L.R(img, x, bot - 36, 84, 32, "ink")
	for yy in range(bot - 35, bot - 5):
		for xx in range(x + 1, x + 83):
			P(img, xx, yy, rampc(["r0", "r1", "r2"], 1.5 - float(yy - bot + 35) / 30.0 + (xx - x) * 0.006, xx, yy))
	L.R(img, x + 1, bot - 35, 82, 1, "r2")
	L.R(img, x + 3, bot - 31, 78, 13, "r0")
	L.text_center(img, "LUA TORTA", x + 44, bot - 28, "y1", 1, "ink")
	L.R(img, x + 84, bot - 22, 22, 18, "ink")
	L.R(img, x + 85, bot - 21, 20, 16, "st1")
	L.R(img, x + 92, bot - 19, 11, 6, "b1")
	P(img, x + 93, bot - 19, "b2")
	L.R(img, x + 104, bot - 10, 3, 3, "y1")
	for wx in [x + 10, x + 62, x + 92]:
		L.ellipse(img, wx + 4.5, bot - 3.5, 4.5, 4.5, "ink")
		L.ellipse(img, wx + 4.5, bot - 3.5, 2.0, 2.0, "g0")
	L.R(img, x + 76, bot - 39, 5, 3, "st2")   # o gancho do cabo

func lua_torta(img: Image, k: float) -> void:
	## a lua falsa: lanterna enorme de papel e arame, torta, pendurada num cacho de balões de lona;
	## k = quanto está acesa (0 apagada .. 1 acesa)
	var c := LUA
	# balões de lona em cima, amarrados no aro da lua
	var bal := [[V(c.x - 16, 58), 6.0, "cream"], [V(c.x - 4, 55), 7.0, "r1"], [V(c.x + 10, 58), 6.0, "y0"],
		[V(c.x + 2, 65), 5.0, "g2"], [V(c.x - 10, 67), 5.0, "r2"]]
	for b in bal:
		var p: Vector2 = b[0]
		curve(img, [p + V(0, b[1]), c + V(-2, -24)], "g1")
	for b in bal:
		var p: Vector2 = b[0]
		var r: float = b[1]
		L.ellipse(img, p.x, p.y, r + 1.0, r + 1.0, "ink")
		L.ellipse(img, p.x, p.y, r, r, b[2])
		L.ellipse(img, p.x - r * 0.35, p.y - r * 0.35, r * 0.35, r * 0.35, L.shade(L.C[b[2]], 1))
		L.line(img, int(p.x), int(p.y - r + 1), int(p.x), int(p.y + r - 1), "ink")   # a costura do gomo
		P(img, int(p.x), int(p.y + r + 1), "br0")
	# o crescente torto: disco menos um disco deslocado, inclinado
	for y in range(int(c.y) - 27, int(c.y) + 28):
		for x in range(int(c.x) - 27, int(c.x) + 28):
			var d0 := Vector2(x, y).distance_to(c)
			var d1 := Vector2(x, y).distance_to(c + V(10, -7))
			if d0 <= 25.0 and d1 > 20.0:
				var edge := d0 > 23.6 or d1 < 21.4
				var lv := k * (1.6 + (d1 - 20.0) / 14.0) + (1.0 - k) * 0.4
				var col := rampc(["br1", "y0", "y1", "y2"], lv, x, y)
				# arame do esqueleto: meridianos e paralelos
				var u := atan2(y - c.y, x - c.x)
				if absf(fmod(u + TAU, 0.42) - 0.21) < 0.025 or posmod(int(d0), 7) == 0:
					col = rampc(["br0", "br1", "y0"], lv * 0.7, x, y)
				if edge:
					col = "br1" if k > 0.5 else "br0"
				P(img, x, y, col)
	# o aro de cima e as amarras
	L.R(img, int(c.x) - 4, int(c.y) - 27, 6, 2, "g0")
	# remendo de papel
	L.R(img, int(c.x) - 14, int(c.y) + 6, 5, 4, "y2" if k > 0.5 else "br1")
	P(img, int(c.x) - 14, int(c.y) + 6, "br1")

func a_fase2_bg(moon_k: float, far_l: bool) -> Image:
	var img: Image = L.blank(640, 360)
	a_sky(img, moon_k)
	if far_l:
		far_lona(img, 92, 74)
	city(img)
	ground_a(img)
	# trailers e caminhão atrás da arquibancada (só o alto aparece por cima do corrimão)
	trailer(img, 16, 172, 64, 24, ["d2", "g0", "g1", "g2"], -1, false)
	trailer(img, 92, 170, 52, 21, ["br0", "br1", "br2", "br3"], -1, false)
	curve(img, sag_pts(V(78, 152), V(94, 152), 4.0, 8), "g1")   # varal entre os trailers
	for i in 3:
		L.R(img, 82 + i * 4, 154 + (1 if i == 1 else 0), 2, 3, ["cream", "r2", "b2"][i])
	truck(img, 500, 178)
	# o trailer dos artistas, no fim do corredor da entrada: porta aberta, luz caindo na terra
	trailer(img, 282, 214, 78, 34, ["st0", "st1", "st2", "st3"], 334, true)
	L.R(img, 336, 214, 7, 2, "br1")   # degrau de madeira
	L.R(img, 335, 216, 9, 1, "br0")
	P(img, 338, 177, "y2")            # lampadinha da porta
	glow(img, V(338, 178), 1.0, 14.0, 0.6)
	for y in range(214, 236):
		for x in range(318, 360):
			var e := Vector2((x - 339) / 22.0, (y - 220) / 8.0).length()
			if e < 1.0 and bayer(x, y) < 0.7 * (1.0 - e):
				shd(img, x, y, 1)
	# lua e o cabo até o caminhão
	if moon_k > 0.0:
		curve(img, sag_pts(LUA + V(4, 23), V(578, 139), 10.0, 30), "g1")
		lua_torta(img, moon_k)
	# --- o fundo da 10a continua do corrimão da arquibancada para baixo
	for x in 640:
		for y in range(cut_a(x), 360):
			img.set_pixel(x, y, ORIG.get_pixel(x, y))
	# corredor da entrada: picadeiro, serragem, palquinho e escadinha (sem a cortina, que era da lona)
	for x in range(269, 372):
		var yb := int(round(pic_back(x)))
		for y in range(yb + 1, 243):
			P(img, x, y, rampc(["br0", "br1", "br2"], 1.2 + hsh(x, y, 4) * 0.8, x, y))
		for y in range(yb - 5, yb + 1):
			var c := "r1"
			if y == yb - 5:
				c = "y1"
			elif y == yb - 4:
				c = "y0"
			elif y == yb:
				c = "ink"
			elif posmod(x, 34) < 2 and y == yb - 2:
				c = "cream"
			P(img, x, y, c)
	L.R(img, 276, 226, 88, 2, "br2")
	L.R(img, 276, 228, 88, 6, "br0")
	for x in range(278, 362, 10):
		L.R(img, x, 228, 1, 6, "ink")
	for i in 3:
		L.R(img, 302 - i * 4, 234 + i * 3, 36 + i * 8, 1, "br2")
		L.R(img, 302 - i * 4, 235 + i * 3, 36 + i * 8, 2, "br0")
	# cabeceiras de madeira nas pontas da arquibancada (antes escondidas pela moldura da cortina)
	for ex in [266, 371]:
		var yt := int(round(row_y(0, ex))) - 7
		L.R(img, ex, yt, 4, 240 - yt, "ink")
		L.R(img, ex + 1, yt + 1, 2, 238 - yt, "br1")
		P(img, ex + 1, yt + 1, "br2")
	# --- mastros, treliça, trapézio, plataforma, holofotes, placa: tudo preso nos mastros, desenhado só acima do corte
	var fg: Image = L.blank(640, 360)
	a_rig(fg, moon_k)
	for y in 360:
		for x in 640:
			if y < cut_a(x):
				var c := fg.get_pixel(x, y)
				if c.a > 0.0:
					img.set_pixel(x, y, c)
	# luz da Lua Torta: borda quente no lado direito dos mastros
	if moon_k > 0.0:
		for mx in [206, 434]:
			for y in range(48, cut_a(mx + 2)):
				if bayer(mx + 2, y) < 0.5 * moon_k:
					P(img, mx + 2, y, "y0" if mx > 300 else "st3")
	return img

func pennants(img: Image, a: Vector2, b: Vector2, sag: float) -> void:
	var n := int(a.distance_to(b))
	var cols := ["r2", "y1", "b2", "cream", "gr2"]
	for i in n + 1:
		var t := float(i) / n
		var p := a.lerp(b, t) + Vector2(0, sag * 4.0 * t * (1.0 - t))
		P(img, int(p.x), int(p.y), "g0")
		if i % 9 == 2:
			var c: String = cols[(i / 9) % cols.size()]
			for k in 6:
				L.R(img, int(p.x) - 3 + k / 2, int(p.y) + 1 + k, 7 - k, 1, c if k < 5 else "ink")
			P(img, int(p.x) - 3, int(p.y) + 1, "ink")

func a_rig(img: Image, moon_k: float) -> void:
	# estais: os cabos que seguram os mastros de pé, esticados até as estacas atrás da arquibancada
	for q in [[206, 20], [206, 112], [434, 620], [434, 528]]:
		L.line(img, q[0], 48, q[1], 190, "g0")
	# mastros (mesmo desenho da 10a)
	for mx in [206, 434]:
		L.R(img, mx - 3, 46, 7, 196, "ink")
		for y in range(46, 242):
			for x in range(mx - 2, mx + 3):
				var lit: int = (x - mx) * (1 if mx < 320 else -1)
				var lv: float = 1.0 + lit * 0.5 + float(y - 46) / 300.0
				P(img, x, y, rampc(["st0", "st1", "st2", "st3"], lv, x, y))
		for y in range(54, 240, 18):
			L.R(img, mx - 3, y, 7, 1, "ink")
			P(img, mx + (1 if mx < 320 else -1), y + 1, "st3")
		# roldana no alto, onde a lona corria
		L.ellipse(img, mx + 0.5, 50.5, 4.0, 4.0, "ink")
		L.ellipse(img, mx + 0.5, 50.5, 2.5, 2.5, "st2")
	for y in [62, 66]:
		L.R(img, 206, y, 228, 1, "st1")
	for x in range(206, 434, 8):
		L.line(img, x, 62, x + 4, 66, "st0")
		L.line(img, x + 4, 66, x + 8, 62, "st0")
	pennants(img, Vector2(206, 74), Vector2(434, 74), 14.0)
	# as cordas que prendiam a lona: arrebentadas, penduradas nas roldanas e balançando no vento
	for q in [[206.0, -1.0, 92.0], [210.0, 1.0, 70.0], [434.0, 1.0, 96.0], [430.0, -1.0, 74.0]]:
		var pts := []
		var x0: float = q[0]
		for i in 25:
			var t := float(i) / 24.0
			pts.append(V(x0 + q[1] * (10.0 * t + 4.0 * sin(t * 6.0)), 52.0 + t * q[2]))
		curve(img, pts, "g1")
		var e: Vector2 = pts[pts.size() - 1]
		P(img, int(e.x) - 1, int(e.y) + 1, "cream")
		P(img, int(e.x) + 1, int(e.y) + 2, "cream")
		P(img, int(e.x), int(e.y) + 2, "g2")
	# os varais de bandeirola das laterais, soltos da parede, caídos ao longo do mastro
	pennants(img, Vector2(203, 80), Vector2(166, 150), 6.0)
	pennants(img, Vector2(437, 80), Vector2(476, 150), 6.0)
	# trapézio parado
	L.line(img, 296, 67, 300, 102, "g1")
	L.line(img, 344, 67, 340, 102, "g1")
	L.R(img, 298, 102, 44, 3, "ink")
	L.R(img, 299, 103, 42, 1, "br2")
	L.R(img, 318, 103, 4, 1, "cream")
	# plataforma do trapezista e escada de corda
	L.R(img, 176, 98, 32, 4, "ink")
	L.R(img, 177, 99, 30, 1, "br2")
	L.R(img, 177, 100, 30, 1, "br0")
	L.R(img, 176, 88, 1, 10, "g0")
	L.R(img, 176, 88, 30, 1, "g0")
	for side in [184, 194]:
		L.line(img, side, 102, side, 236, "g0")
	for y in range(106, 236, 6):
		L.R(img, 184, y, 11, 1, "br1")
	# a placa CIRCO LUA TORTA continua pendurada na treliça pelas 2 correntes
	for cx in [262, 378]:
		for y in range(67, 112):
			if y % 2 == 0:
				P(img, cx, y, "g0")
	img.blit_rect(ORIG, Rect2i(254, 112, 132, 32), Vector2i(254, 112))
	# holofotes nos mastros
	for hp in [[212, 150, 1], [428, 150, -1]]:
		var hx: int = hp[0]
		var hy: int = hp[1]
		var fc: int = hp[2]
		L.R(img, hx - 3 + (0 if fc > 0 else -6), hy - 4, 12, 2, "ink")
		L.R(img, hx - 1 + (0 if fc > 0 else -8), hy - 1, 10, 9, "ink")
		L.R(img, hx + (0 if fc > 0 else -7), hy, 8, 7, "d2")
		L.R(img, hx + (0 if fc > 0 else -7), hy, 8, 1, "g0")
		L.R(img, hx + (6 if fc > 0 else -7), hy + 1, 2, 5, "white")
		L.R(img, hx + (6 if fc > 0 else -7), hy + 1, 1, 5, "y2")

func a_fase2() -> Image:
	var im := a_fase2_bg(1.0, true)
	blit(im, CB[0], 0, CROWD_Y)
	feet_shadow(im, 296)
	feet_shadow(im, 346)
	blit(im, PLAYER, 296 - 56, 318 - 98)
	var rb := rabbit_fighter(false)
	blit(im, rb, 346 - 45, 318 - 118)
	blit(im, ROPES, 0, ROPES_Y)
	blit(im, FRONT[0], 0, FRONT_Y)
	return im

func lona_edge(x: float) -> float:
	return 104.0 - 18.0 * sin(PI * x / 640.0) - 0.07 * (x - 320.0)

func a_momento() -> Image:
	var im := a_fase2_bg(0.55, false)
	# a lona inteira subindo: gomos vermelho/creme indo para o alto, lado de baixo aceso pelos holofotes,
	# a sanefa recortada com o friso dourado (a mesma da 10a) na borda; a direita já levantou e mostra a lua
	var apex := Vector2(320, -160)
	for x in 640:
		var e := lona_edge(x)
		for y in range(46, int(e) + 1):
			var v := Vector2(x, y) - apex
			var ang := atan2(v.x, v.y) / 0.06 + 100.0
			var s := int(floor(ang))
			var t := 1.0 - (e - y) / 70.0
			var lv := 0.4 + t * 2.0 * (0.6 + 0.4 * clampf(1.0 - absf(x - 320) / 400.0, 0.0, 1.0))
			var c := rampc(["ink", "r0", "r1", "r2"], lv, x, y) if s % 2 == 0 else rampc(["ink", "d1", "g0", "g1"], lv, x, y)
			var fr := ang - s
			if fr * v.length() * 0.06 < 1.0:
				c = "ink"
			# dobras do pano subindo
			if sin(x * 0.09 + y * 0.02) > 0.92 and t > 0.3:
				c = "ink" if s % 2 == 0 else c
			P(im, x, y, c)
		var yb := int(e)
		P(im, x, yb + 1, "y0")
		var u := float(posmod(x, 16)) - 7.5
		var dp := int(round(sqrt(maxf(0.0, 64.0 - u * u)) * 0.8))
		for y in range(yb + 2, yb + 3 + dp):
			P(im, x, y, rampc(["r0", "r1", "r2"] if (x / 16) % 2 == 0 else ["g0", "g1", "g2"], 1.4, x, y))
		P(im, x, yb + 3 + dp, "ink")
		if x % 16 == 8:
			P(im, x, yb + 4 + dp, "y0")
			P(im, x, yb + 5 + dp, "y1")
	# as cordas da lona ainda presas: esticadas da borda da lona até as roldanas dos mastros
	for q in [[206, 60], [206, 150], [434, 400], [434, 500]]:
		var ex: int = q[1]
		curve(im, [V(q[0], 52), V(ex, lona_edge(ex) + 4)], "cream")
	# vento: riscos subindo
	var rng := RandomNumberGenerator.new()
	rng.seed = 55
	for i in 46:
		var x := rng.randi_range(0, 639)
		var y := rng.randi_range(int(lona_edge(x)) + 14, cut_a(x) - 6)
		if y >= cut_a(x) - 6:
			continue
		var c := "g1" if i % 3 else "cream"
		for k in rng.randi_range(3, 7):
			P(im, x, y + k, c)
	# os holofotes viram para o coelho: fachos fortes até ele, no meio do ringue
	for hp in [Vector2(218, 154), Vector2(422, 154)]:
		beam(im, hp, V(328, 312), 3.0, 34.0, 0.5)
	blit(im, CB[1], 0, CROWD_Y)
	# a cartola no chão do ringue, com o Magno guardado (fumacinha e brilho)
	var hx := 280
	var hy := 318
	L.ellipse(im, hx + 0.5, hy + 0.5, 11.0, 3.0, "ink")
	L.ellipse(im, hx + 0.5, hy + 0.5, 10.0, 2.0, "d1")
	L.R(im, hx - 7, hy - 15, 15, 15, "ink")
	L.R(im, hx - 6, hy - 14, 13, 14, "d1")
	L.R(im, hx - 6, hy - 14, 2, 14, "d2")
	L.R(im, hx - 6, hy - 6, 13, 3, "p1")
	L.ellipse(im, hx + 0.5, hy - 15.5, 7.0, 2.0, "ink")
	for sp in [V(hx - 6, hy - 24), V(hx + 4, hy - 30), V(hx + 9, hy - 21), V(hx - 1, hy - 36)]:
		pmap(im, int(sp.x) - 1, int(sp.y) - 1, [".#.", "#Y#", ".#."], {"#": "y1", "Y": "y2"})
	feet_shadow(im, 334)
	var rb := rabbit_fighter(true)
	blit(im, rb, 334 - 45, 318 - 118)
	# a corda que ele puxa: da pata até a roldana do mastro da esquerda
	curve(im, [V(326, 204), V(209, 54)], "cream")
	curve(im, [V(327, 205), V(210, 55)], "br2")
	blit(im, ROPES, 0, ROPES_Y)
	blit(im, FRONT[1], 0, FRONT_Y)
	return im

func rabbit_fighter(pull: bool) -> Image:
	## SILHUETA DE MARCAÇÃO do coelho lutador (o Artista de Personagens faz o de verdade): cinza, orelha caída até o
	## ombro, focinho e barriga claros, pé comprido, luvas brancas de mágico, gravata-borboleta, cartola na cabeça
	## (na luta) ou no chão (no momento). Virado para a esquerda, pés em (45,118).
	var im: Image = L.blank(90, 124)
	# perna de trás e orelha de trás
	cap(im, V(50, 84), V(56, 100), 5.0, "g1")
	cap(im, V(56, 100), V(54, 112), 4.0, "g1")
	L.ellipse(im, 50.0, 115.5, 9.0, 3.0, "g1")
	cap(im, V(46, 30), V(60, 36), 3.5, "g1")
	cap(im, V(60, 36), V(64, 52), 3.0, "g1")
	# braço de trás
	if pull:
		cap(im, V(48, 54), V(46, 34), 3.5, "g1")
		cap(im, V(46, 34), V(42, 18), 3.5, "g1")
		L.ellipse(im, 41.0, 15.0, 5.0, 5.0, "g3")
	else:
		cap(im, V(48, 54), V(42, 64), 3.5, "g1")
		cap(im, V(42, 64), V(32, 56), 3.5, "g1")
		L.ellipse(im, 29.0, 54.0, 5.0, 5.0, "g3")
	# corpo
	L.ellipse(im, 44.0, 68.0, 13.0, 19.0, "g2")
	L.ellipse(im, 38.0, 72.0, 7.0, 12.0, "g3")
	L.ellipse(im, 58.0, 78.0, 4.0, 4.0, "white")
	# perna da frente
	cap(im, V(40, 84), V(30, 98), 5.5, "g2")
	cap(im, V(30, 98), V(32, 112), 4.0, "g2")
	L.ellipse(im, 24.0, 115.5, 10.0, 3.0, "g2")
	# cabeça
	L.ellipse(im, 38.0, 40.0, 11.0, 10.0, "g2")
	L.ellipse(im, 29.0, 44.0, 5.0, 4.0, "g3")
	# orelha da frente, caída até o ombro
	cap(im, V(40, 30), V(52, 30), 3.5, "g2")
	cap(im, V(52, 30), V(56, 48), 3.0, "g2")
	# braço da frente
	if pull:
		cap(im, V(38, 54), V(34, 32), 4.0, "g2")
		cap(im, V(34, 32), V(33, 14), 4.0, "g2")
		L.ellipse(im, 33.0, 10.0, 5.5, 5.5, "white")
	else:
		cap(im, V(38, 54), V(28, 62), 4.0, "g2")
		cap(im, V(28, 62), V(18, 52), 4.0, "g2")
		L.ellipse(im, 15.0, 50.0, 5.5, 5.5, "white")
	vol_shade(im)
	# detalhes por cima do volume
	pmap(im, 32, 50, ["#.#", "###", "#.#"], {"#": "r2"})
	P(im, 33, 51, "r1")
	P(im, 25, 42, "r3")
	L.R(im, 31, 37, 5, 1, "ink")
	L.R(im, 32, 36, 4, 1, "g1")
	P(im, 33, 38, "ink")
	L.R(im, 27, 47, 3, 1, "g1")
	if not pull:
		L.R(im, 26, 28, 22, 2, "ink")
		L.R(im, 27, 28, 20, 1, "d2")
		L.R(im, 30, 13, 15, 15, "ink")
		L.R(im, 31, 14, 13, 14, "d1")
		L.R(im, 31, 14, 2, 14, "d2")
		L.R(im, 31, 23, 13, 3, "p1")
		P(im, 40, 24, "y1")
	return outline_layer(im)

# ================================================================== B. O VISITANTE
const HOR_B := 196
const DISC_A := Vector2(320, 76)
const DISC_M := Vector2(330, 150)

func hill(x: float) -> float:
	return 196.0 - 112.0 * exp(-pow((x - 500.0) / 150.0, 2.0)) - 34.0 * exp(-pow((x - 90.0) / 110.0, 2.0))

const POSTES := [[490, 90], [462, 104], [432, 116], [404, 128], [440, 140], [486, 148], [532, 156], [574, 166],
	[536, 178], [480, 184], [420, 188], [360, 192]]

func b_bg(moment: bool) -> Image:
	var img: Image = L.blank(640, 360)
	L.R(img, 0, 0, 640, 360, "ink")
	var dc := DISC_M if moment else DISC_A
	for y in range(46, HOR_B + 1):
		for x in 640:
			P(img, x, y, rampc(["ink", "d1", "b0"], float(y - 46) / 150.0 * 1.8 + 0.1, x, y))
	stars(img, 2002, 48, 170, 300, Vector2(-999, -999), 0.0)
	# o morro com as casas (janelas apagadas; no momento, as de baixo ainda acesas)
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242
	for x in 640:
		var hy := int(hill(x))
		for y in range(hy, HOR_B + 1):
			P(img, x, y, "ink" if bayer(x, y) < 0.5 else "d1")
		P(img, x, hy, "b0")
	for x0 in range(0, 640, 13):
		var hy := hill(x0 + 6)
		var y := hy + 3.0
		while y < HOR_B - 4:
			if rng.randf() < 0.78:
				var w := rng.randi_range(9, 14)
				var h := rng.randi_range(7, 10)
				var xi := x0 + rng.randi_range(-2, 2)
				var yi := int(y)
				var wall: String = ["d2", "g0", "st0", "br0"][rng.randi_range(0, 3)]
				L.R(img, xi, yi, w, h, "ink")
				L.R(img, xi + 1, yi + 1, w - 2, h - 1, wall)
				L.R(img, xi, yi, w, 1, "g1" if wall != "br0" else "br1")
				for wx in range(xi + 2, xi + w - 2, 4):
					var lit := moment and yi > 150 and rng.randf() < 0.55
					var tv := (not moment) and rng.randf() < 0.07
					L.R(img, wx, yi + 3, 2, 2, "y1" if lit else ("b1" if tv else "ink"))
					if lit:
						shd(img, wx, yi + 5, 1)
				# laje com caixa-d'água azul de algumas
				if rng.randf() < 0.25:
					L.R(img, xi + 2, yi - 3, 5, 3, "ink")
					L.R(img, xi + 3, yi - 2, 3, 2, "b1")
			y += rng.randi_range(9, 13)
	# a rua do morro com os postes (apagando em onda, da caixa-d'água para o campo)
	for i in POSTES.size() - 1:
		L.line(img, POSTES[i][0], POSTES[i][1] + 1, POSTES[i + 1][0], POSTES[i + 1][1] + 1, "d2")
	for i in POSTES.size():
		var px: int = POSTES[i][0]
		var py: int = POSTES[i][1]
		L.R(img, px, py - 9, 1, 9, "g0")
		L.R(img, px - 2, py - 10, 3, 1, "g0")
		var on := moment and i >= 6
		if on:
			glow(img, V(px - 2, py - 9), 1.0, 9.0, 0.9)
			L.R(img, px - 3, py - 9, 2, 1, "y2")
			P(img, px - 2, py - 8, "y1")
		else:
			L.R(img, px - 3, py - 9, 2, 1, "g1")
	# a caixa-d'água do morro, no alto
	var cx := 500
	var cy := int(hill(500)) - 2
	for lx in [cx - 7, cx + 7]:
		L.line(img, lx, cy, lx + (3 if lx < cx else -3), cy - 14, "d2")
	L.R(img, cx - 10, cy - 26, 21, 12, "ink")
	for yy in range(cy - 25, cy - 15):
		for xx in range(cx - 9, cx + 10):
			P(img, xx, yy, rampc(["d1", "st0", "st1"], 1.3 - (xx - cx + 9) * 0.07, xx, yy))
	L.R(img, cx - 9, cy - 25, 19, 1, "st1")
	# o muro do campo, com a pintura gasta
	for y in range(HOR_B, 214):
		for x in 640:
			P(img, x, y, rampc(["ink", "d1", "d2", "g0"], 1.6 + (hsh(x, y, 3) - 0.5) * 0.6 - (0.6 if y > 210 else 0.0), x, y))
	L.R(img, 0, HOR_B, 640, 1, "g0")
	L.text_center(img, "BREJO F.C.", 560, 202, "d2", 1)
	L.text_center(img, "PROIBIDO SOLTAR PIPA", 92, 202, "d2", 1)
	# o gramado: faixas de corte em perspectiva, terra gasta no meio, linha do meio de cal
	for y in range(214, 360):
		for x in 640:
			var gx := 320.0 + (x - 320.0) / kf(y)
			var stripe := posmod(int(floor(gx / 44.0)), 2) == 0
			var t := float(y - 214) / 146.0
			var lv := 0.8 + t * 1.2 + (0.35 if stripe else 0.0) + (hsh(x / 2, y, 7) - 0.5) * 0.4
			var c := rampc(["ink", "gr0", "gr1", "gr2"], lv, x, y)
			var worn := Vector2((x - 320.0) / 120.0, (y - 300.0) / 30.0).length()
			if worn < 1.0 and hsh(x, y, 9) > 0.35 + worn * 0.5:
				c = rampc(["br0", "br1"], 0.6 + t, x, y)
			if absf(x - 320.0) < 0.6 + t * 0.8 and hsh(x, y, 2) > 0.2:
				c = "g3"
			P(img, x, y, c)
	# o círculo central: queimado pelo disco num anel perfeito (no momento, o anel ainda brilhando)
	for y in range(250, 356):
		for x in 640:
			var e := Vector2((x - 320.0) / 214.0, (y - 302.0) / 44.0).length()
			if absf(e - 1.0) < 0.05:
				if moment:
					P(img, x, y, "white" if absf(e - 1.0) < 0.018 else ("b3" if bayer(x, y) < 0.7 else "y2"))
				else:
					P(img, x, y, "ink" if bayer(x, y) < 0.55 else ("br0" if hsh(x, y, 1) > 0.15 else "y0"))
			elif absf(e - 1.0) < 0.09 and bayer(x, y) < 0.5:
				shd(img, x, y, 1 if moment else -1)
	# arquibancada de madeira de 3 degraus, apoiada no chão na frente do muro, com o bairro de pijama
	b_bleacher(img, moment)
	# o placar pintado à mão, em 2 pés de madeira
	for px in [40, 116]:
		L.R(img, px, 186, 4, 50, "ink")
		L.R(img, px + 1, 186, 2, 50, "br1")
	L.R(img, 28, 160, 102, 30, "ink")
	for yy in range(161, 189):
		for xx in range(29, 129):
			P(img, xx, yy, rampc(["gr0", "gr1"], 0.6 + hsh(xx / 3, yy, 1) * 0.6, xx, yy))
	L.R(img, 29, 161, 100, 1, "gr1")
	L.text_center(img, "BREJO", 79, 164, "cream", 1)
	L.text_center(img, "0 x 0 ???", 79, 177, "y1", 1)
	for sx in [36, 120]:
		pmap(img, sx - 2, 165, ["..#..", "#####", ".###.", ".#.#."], {"#": "cream"})
	L.R(img, 40, 236, 6, 1, "ink")
	L.R(img, 114, 236, 6, 1, "ink")
	# gols portáteis nos 2 cantos de trás (a trave de dentro é o poste do ringue) e a rede
	b_goal(img, 151, 95)
	b_goal(img, 489, 545)
	# banco de reserva (esquerda) e saco de bolas (direita), atrás do alambrado
	L.R(img, 12, 290, 88, 4, "ink")
	L.R(img, 13, 290, 86, 1, "br2")
	L.R(img, 13, 291, 86, 2, "br1")
	for lx in [16, 54, 94]:
		L.R(img, lx, 294, 3, 10, "ink")
		L.R(img, lx + 1, 294, 1, 9, "br0")
	L.R(img, 20, 270, 88, 3, "ink")
	L.R(img, 21, 270, 86, 1, "br2")
	for lx in [22, 96]:
		L.R(img, lx, 273, 3, 17, "ink")
	L.R(img, 64, 278, 14, 12, "ink")
	L.R(img, 65, 279, 12, 10, "r1")
	L.R(img, 65, 279, 12, 2, "cream")
	L.R(img, 69, 276, 4, 2, "ink")
	L.R(img, 28, 286, 18, 4, "b2")   # toalha dobrada
	L.R(img, 28, 286, 18, 1, "b3")
	for xx in range(10, 104):
		if bayer(xx, 304) < 0.7:
			shd(img, xx, 304, -1)
	L.ellipse(img, 572.5, 292.5, 14.0, 11.0, "ink")
	L.ellipse(img, 572.5, 292.5, 13.0, 10.0, "br1")
	for bp in [V(566, 286), V(576, 284), V(580, 292), V(568, 294)]:
		L.ellipse(img, bp.x, bp.y, 3.0, 3.0, "cream")
		P(img, int(bp.x), int(bp.y), "ink")
	L.R(img, 568, 280, 9, 2, "br0")
	for xx in range(556, 590):
		if bayer(xx, 303) < 0.7:
			shd(img, xx, 303, -1)
	# os refletores velhos do campo, acesos em verde, nos postes de ferro
	for rp in [[14, 1], [626, -1]]:
		b_floodlight(img, rp[0], rp[1])
	for rp in [[V(20, 68), V(250, 300)], [V(620, 68), V(390, 300)]]:
		beam_tint(img, rp[0], rp[1], 6.0, 90.0, 0.5,
			{"ink": "gr0", "d1": "gr0", "d2": "gr1", "g0": "gr1", "br0": "gr1", "gr0": "gr1", "gr1": "gr2"})
	# o disco
	b_disc(img, dc, 1.35 if moment else 1.0)
	var bot := dc + V(0, 14.0 if moment else 11.0)
	var w1 := 214.0
	beam_tint(img, bot, V(320, 302), 22.0 if moment else 16.0, w1, 0.62 if moment else 0.42,
		{"ink": "b0", "d1": "b0", "d2": "b1", "g0": "b1", "gr0": "b1", "gr1": "b2", "br0": "b1", "br1": "b2", "st0": "b1"})
	for y in range(256, 352):
		for x in 640:
			var e := Vector2((x - 320.0) / 205.0, (y - 302.0) / 41.0).length()
			if e < 1.0 and bayer(x, y) < (0.55 if moment else 0.3) * (1.0 - e * 0.5):
				shd(img, x, y, 1)
	return img

func b_bleacher(img: Image, moment: bool) -> void:
	var x0 := 168
	var x1 := 472
	for k in 3:
		var seat := 218 + k * 8
		L.R(img, x0 + k * 3, seat, x1 - x0 - k * 6, 2, "br2")
		L.R(img, x0 + k * 3, seat + 1, x1 - x0 - k * 6, 1, "br1")
		for y in range(seat + 2, seat + 8):
			for x in range(x0 + k * 3, x1 - k * 3):
				P(img, x, y, rampc(["ink", "br0"], 0.7 - (y - seat - 2) * 0.1, x, y))
		for x in range(x0 + k * 3, x1 - k * 3, 30):
			L.R(img, x, seat + 2, 1, 6, "ink")
	for lx in [x0, x1 - 2]:
		L.R(img, lx, 214, 2, 28, "br1")
	L.R(img, x0, 213, x1 - x0, 1, "br1")   # corrimão
	# o bairro de pijama: gente sentada nos degraus, recortada pelo luar azul do disco
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	var pj := [["b2", "b3"], ["r1", "r2"], ["cream", "g2"], ["gr1", "gr2"], ["p1", "p2"], ["y0", "cream"]]
	for k in 3:
		var seat := 218 + k * 8
		var x := x0 + 8 + rng.randi_range(0, 10)
		while x < x1 - 10:
			if rng.randf() < 0.72:
				var p: Array = pj[rng.randi_range(0, pj.size() - 1)]
				var stand := moment and rng.randf() < 0.3
				var top := seat - (14 if stand else 10)
				L.R(img, x - 3, top + 3, 7, seat - top - 3, "ink")
				for yy in range(top + 4, seat):
					for xx in range(x - 2, x + 3):
						P(img, xx, yy, p[0] if (yy % 2 == 0) else p[1])
				L.ellipse(img, x + 0.5, top + 1.5, 2.5, 2.5, "ink")
				L.ellipse(img, x + 0.5, top + 1.5, 1.5, 1.5, "sk0" if rng.randf() < 0.5 else "br1")
				P(img, x, top, "b3")
				if stand and rng.randf() < 0.5:
					L.R(img, x + 3, top - 6, 1, 8, "ink")   # braço apontando para o céu
			x += rng.randi_range(9, 16)

func b_goal(img: Image, xin: int, xout: int) -> void:
	## gol portátil de ferro branco no canto de trás do ringue; a rede fica para trás (mais alto na tela)
	var h := 48
	var gy := 262
	var xl := mini(xin, xout)
	var xr := maxi(xin, xout)
	# rede: a moldura de trás e a malha
	var back := 8
	for y in range(gy - h - back + 2, gy - back + 1):
		for x in range(xl + 2, xr - 1):
			if posmod(x + y, 5) == 0 or posmod(x - y, 5) == 0:
				P(img, x, y, "g1" if bayer(x, y) < 0.5 else "g0")
	for x in range(xl + 2, xr - 1):
		if (x + gy) % 5 == 0:
			L.line(img, x, gy - back, x, gy, "g0")
	L.line(img, xl, gy - h, xl + 3, gy - h - back, "st2")
	L.line(img, xr, gy - h, xr - 3, gy - h - back, "st2")
	L.R(img, xl + 3, gy - h - back, xr - xl - 5, 1, "st2")
	L.R(img, xl + 2, gy - back, xr - xl - 3, 1, "g0")
	# a trave de fora e o travessão (a de dentro é o poste do ringue)
	var xo := xout
	L.R(img, xo - 2, gy - h - 1, 5, h + 1, "ink")
	L.R(img, xo - 1, gy - h, 3, h, "st3")
	P(img, xo - 1 + (0 if xo < 320 else 2), gy - h + 4, "white")
	L.R(img, xl - 1, gy - h - 2, xr - xl + 3, 4, "ink")
	L.R(img, xl, gy - h - 1, xr - xl + 1, 2, "st3")
	L.R(img, xl, gy - h - 1, xr - xl + 1, 1, "white")
	for x in range(xl - 2, xr + 3):
		if bayer(x, gy + 1) < 0.6:
			shd(img, x, gy + 1, -1)

func b_floodlight(img: Image, x: int, dir: int) -> void:
	## poste de ferro de treliça com o quadro de 4 refletores velhos, acesos sozinhos em verde
	for y in range(66, 240):
		P(img, x - 2, y, "ink")
		P(img, x + 2, y, "ink")
		P(img, x - 1, y, "st0")
		P(img, x + 1, y, "st0")
		if y % 8 == 0:
			L.line(img, x - 2, y, x + 2, y + 4, "st1")
	L.R(img, x - 5, 238, 11, 3, "ink")
	L.R(img, x - 9 if dir > 0 else x - 12, 52, 22, 16, "ink")
	for i in 4:
		var lx := (x - 8 if dir > 0 else x - 11) + (i % 2) * 10
		var ly := 53 + (i / 2) * 7
		L.R(img, lx, ly, 9, 6, "st0")
		L.R(img, lx + 1, ly + 1, 7, 4, "gr2")
		L.R(img, lx + 2, ly + 1, 4, 2, "gr3")
		P(img, lx + 3, ly + 2, "y2")
	glow(img, V(x + 2 * dir, 60), 8.0, 30.0, 0.6)

func b_disc(img: Image, c: Vector2, s: float) -> void:
	## o disco: casco de aço com a faixa de luzes, cúpula de vidro, a boca de luz embaixo
	var rx := 62.0 * s
	var ry := 11.0 * s
	glow(img, c + V(0, 4), rx * 0.9, rx * 1.5, 0.45, 2.6)
	L.ellipse(img, c.x, c.y - ry * 0.7, rx * 0.36 + 1.0, ry * 1.2 + 1.0, "ink")
	for y in range(int(c.y - ry * 2.0), int(c.y)):
		for x in range(int(c.x - rx * 0.36), int(c.x + rx * 0.36) + 1):
			if Vector2((x - c.x) / (rx * 0.36), (y - (c.y - ry * 0.7)) / (ry * 1.2)).length() <= 1.0:
				var lv := 1.8 - (x - c.x) / (rx * 0.36) - float(y - c.y + ry * 2.0) / (ry * 2.0) * 0.6
				P(img, x, y, rampc(["b0", "b1", "b2", "b3"], lv, x, y))
	L.ellipse(img, c.x, c.y, rx + 1.0, ry + 1.0, "ink")
	for y in range(int(c.y - ry), int(c.y + ry) + 1):
		for x in range(int(c.x - rx), int(c.x + rx) + 1):
			var e := Vector2((x - c.x) / rx, (y - c.y) / ry)
			if e.length() <= 1.0:
				var lv := 3.0 - (y - c.y + ry) / (2.0 * ry) * 3.2 - e.x * 0.5
				P(img, x, y, rampc(["st0", "st1", "st2", "st3", "white"], lv, x, y))
	var n := int(rx / 5.0)
	for i in range(-n, n + 1):
		var lx := int(c.x + i * 5)
		var ly := int(c.y + 1)
		L.R(img, lx, ly, 2, 2, "y2" if posmod(i, 3) == 0 else ("gr3" if posmod(i, 3) == 1 else "b3"))
	L.R(img, int(c.x - rx) + 2, int(c.y) - 1, int(rx * 2) - 3, 1, "ink")
	L.ellipse(img, c.x, c.y + ry * 0.85, rx * 0.32, 2.5 * s, "ink")
	L.ellipse(img, c.x, c.y + ry * 0.85, rx * 0.28, 1.6 * s, "b3")
	L.R(img, int(c.x - rx * 0.15), int(c.y + ry * 0.85), int(rx * 0.3), 1, "white")

func b_post(img: Image, base: Vector2i, h: int, w: int, front: bool) -> void:
	if front:
		## estaca de madeira fincada na grama, com a corda enrolada
		var ww := w + 2
		var x0 := base.x - ww / 2
		L.R(img, x0 - 1, base.y - h - 1, ww + 2, h + 2, "ink")
		for y in range(base.y - h, base.y):
			for x in range(x0, x0 + ww):
				var lv := 1.4 + (0.9 if x == x0 else (-0.8 if x == x0 + ww - 1 else 0.0)) + hsh(x, y / 3, 2) * 0.4
				P(img, x, y, rampc(["br0", "br1", "br2", "br3"], lv, x, y))
		L.R(img, x0, base.y - h, ww, 1, "br3")
		for i in 3:
			var ry := base.y - int(round(POST_H * ROPE_F[i]))
			L.R(img, x0, ry - 1, ww, 3, "g2")
			L.R(img, x0, ry - 1, ww, 1, "cream")
	else:
		## trave de dentro do gol (ferro branco): as cordas são amarradas nela
		L.R(img, base.x - 2, base.y - 48 - 1, 5, 48 + 1, "ink")
		L.R(img, base.x - 1, base.y - 48, 3, 48, "st3")
		P(img, base.x - 1, base.y - 44, "white")

func ring_b(img: Image, front: Image) -> void:
	var xl_t := x_at(XL_B, CANVAS_TOP)
	var xr_t := x_at(XR_B, CANVAS_TOP)
	var h_back := int(round(POST_H * kf(CANVAS_TOP)))
	var rope := ["cream", "g2"]
	for p in [Vector2i(int(round(xl_t)), CANVAS_TOP), Vector2i(int(round(xr_t)), CANVAS_TOP)]:
		b_post(img, p, h_back, 3, false)
	for i in 3:
		var yb := CANVAS_TOP - int(round(h_back * ROPE_F[i]))
		var x0 := int(round(xl_t)) + 2
		var w := int(round(xr_t - xl_t)) - 3
		for x in range(x0, x0 + w):
			var sag := int(round(2.5 * sin(PI * float(x - x0) / w)))
			P(img, x, yb + sag, rope[0])
			P(img, x, yb + sag + 1, rope[1])
	for side in [[XL_B, xl_t], [XR_B, xr_t]]:
		var xf: int = side[0]
		var xb := int(round(float(side[1])))
		for tgt in [img, front]:
			for i in 3:
				var yf := CANVAS_BOT - int(round(POST_H * ROPE_F[i]))
				var yb := CANVAS_TOP - int(round(h_back * ROPE_F[i]))
				L.line(tgt, xf, yf, xb, yb, rope[0])
				L.line(tgt, xf, yf + 1, xb, yb + 1, rope[1])
				L.line(tgt, xf, yf + 2, xb, yb + 1, "ink")
			b_post(tgt, Vector2i(xf, CANVAS_BOT), POST_H, 5, true)
	# sombra das estacas e das cordas na grama
	for xf in [XL_B, XR_B]:
		for x in range(xf - 6, xf + 7):
			if bayer(x, CANVAS_BOT + 1) < 0.7:
				shd(img, x, CANVAS_BOT + 1, -2)

func b_fence() -> Image:
	## alambrado nos 2 cantos da frente: tela de arame em losango presa em canos, com um buraco remendado à esquerda
	var fl: Image = L.blank(640, 48)
	for y in range(6, 48):
		for x in 640:
			if x >= 136 and x <= 504:
				continue
			if posmod(x + y, 6) == 0 or posmod(x - y, 6) == 0:
				var hole := Vector2((x - 44) / 11.0, (y - 26) / 9.0).length() < 1.0
				if hole:
					continue
				P(fl, x, y, "st1" if bayer(x, y) < 0.4 else "g0")
	# o remendo: arame torto amarrado em volta do buraco
	L.ring(fl, 44.5, 26.5, 12.0, 10.0, 1.0, "br1")
	for y in range(19, 34, 4):
		L.line(fl, 36, y, 52, y + 2, "br1")
	for q in [[8, 0], [70, 0], [128, 0], [512, 0], [572, 0], [632, 0]]:
		var px: int = q[0]
		L.R(fl, px - 2, 2, 5, 46, "ink")
		L.R(fl, px - 1, 2, 3, 46, "st1")
		L.R(fl, px - 1, 2, 1, 46, "st2")
	L.R(fl, 0, 3, 136, 3, "ink")
	L.R(fl, 0, 4, 136, 1, "st2")
	L.R(fl, 505, 3, 135, 3, "ink")
	L.R(fl, 505, 4, 135, 1, "st2")
	clear_rect(fl, Rect2i(138, 0, 365, 48))
	return fl

func visitante(ladder: bool) -> Image:
	## SILHUETA DE MARCAÇÃO do Visitante (o Artista faz o de verdade): terno, chapéu com a antena furando, máscara de
	## borracha com o bigode de cabeça para baixo, um pedaço de pele verde no pescoço. Virado para a esquerda, pés (45,118).
	var im: Image = L.blank(90, 124)
	cap(im, V(50, 82), V(56, 100), 5.0, "d1")
	cap(im, V(56, 100), V(54, 112), 4.0, "d1")
	L.ellipse(im, 52.0, 115.5, 8.0, 3.0, "ink")
	if ladder:
		cap(im, V(48, 54), V(54, 40), 3.5, "d2")
		L.ellipse(im, 55.0, 37.0, 4.0, 4.0, "sk1")
	else:
		cap(im, V(48, 54), V(42, 64), 3.5, "d2")
		cap(im, V(42, 64), V(32, 56), 3.5, "d2")
		L.ellipse(im, 29.0, 54.0, 4.5, 4.5, "sk1")
	L.ellipse(im, 44.0, 64.0, 13.0, 20.0, "g0")
	L.R(im, 33, 50, 7, 16, "cream")
	L.R(im, 35, 52, 2, 13, "r2")
	if ladder:
		cap(im, V(40, 84), V(36, 96), 5.5, "d2")
		cap(im, V(36, 96), V(34, 104), 4.0, "d2")
		L.ellipse(im, 28.0, 107.5, 8.0, 3.0, "ink")
	else:
		cap(im, V(40, 84), V(30, 98), 5.5, "d2")
		cap(im, V(30, 98), V(32, 112), 4.0, "d2")
		L.ellipse(im, 25.0, 115.5, 9.0, 3.0, "ink")
	L.ellipse(im, 38.0, 38.0, 10.0, 11.0, "sk1")
	L.ellipse(im, 30.0, 41.0, 4.0, 4.0, "sk1")
	if ladder:
		cap(im, V(38, 54), V(30, 42), 4.0, "g0")
		L.ellipse(im, 28.0, 39.0, 4.5, 4.5, "sk1")
	else:
		cap(im, V(38, 54), V(28, 62), 4.0, "g0")
		cap(im, V(28, 62), V(18, 52), 4.0, "g0")
		L.ellipse(im, 15.0, 50.0, 5.0, 5.0, "sk1")
	vol_shade(im)
	# rosto de borracha: olho no buraco, bigode de cabeça para baixo, a borda da máscara e a pele verde
	L.R(im, 31, 35, 4, 3, "ink")
	P(im, 32, 36, "gr3")
	pmap(im, 27, 43, [".###.", "#...#"], {"#": "ink"})
	L.R(im, 41, 47, 8, 1, "sk0")
	L.R(im, 44, 48, 4, 2, "gr2")
	P(im, 45, 48, "gr3")
	# chapéu com a antena furando
	L.R(im, 25, 26, 27, 2, "ink")
	L.R(im, 26, 26, 25, 1, "br2")
	L.R(im, 30, 16, 17, 10, "ink")
	L.R(im, 31, 17, 15, 9, "br1")
	L.R(im, 31, 17, 15, 1, "br2")
	L.R(im, 31, 22, 15, 2, "ink")
	L.line(im, 41, 16, 45, 5, "g2")
	L.ellipse(im, 45.0, 4.0, 2.0, 2.0, "gr3")
	P(im, 44, 3, "y2")
	# 3 dedos na luva
	if not ladder:
		for i in 3:
			P(im, 12, 48 + i * 2, "sk0")
	return outline_layer(im)

func b_arena() -> Image:
	var im := b_bg(false)
	var ropes_full: Image = L.blank(640, 360)
	ring_b(im, ropes_full)
	feet_shadow(im, 296)
	feet_shadow(im, 346)
	blit(im, PLAYER, 296 - 56, 318 - 98)
	blit(im, visitante(false), 346 - 45, 318 - 118)
	var rs: Image = ropes_full.get_region(Rect2i(0, ROPES_Y, 640, SKIRT_BOT - ROPES_Y))
	check_ropes(rs, "B _ropes_side")
	blit(im, rs, 0, ROPES_Y)
	var fl := b_fence()
	check_front(fl, "B _crowd_front")
	blit(im, fl, 0, FRONT_Y)
	return im

func b_momento() -> Image:
	var im := b_bg(true)
	# a escadinha do disco até a grama, e ele descendo ajeitando a gravata
	var top := DISC_M + V(26, 12)
	var bot := V(372, 292)
	for off in [0, 8]:
		curve(im, [top + V(off, 0), bot + V(off, 0)], "ink")
		curve(im, [top + V(off + 1, 0), bot + V(off + 1, 0)], "st2")
	for i in range(1, 14):
		var p := top.lerp(bot, i / 14.0)
		L.R(im, int(p.x), int(p.y), 9, 1, "st3")
	for x in range(360, 392):
		if bayer(x, 293) < 0.7:
			shd(im, x, 293, -2)
	var v := visitante(true)
	blit(im, v, 360 - 45, 262 - 118)
	blit(im, b_fence(), 0, FRONT_Y)
	return im

# ================================================================== PRANCHA
func titulo(im: Image, s: String, x: int, y: int) -> void:
	L.text(im, s, x, y, "y1", 2, "ink")

func sub(im: Image, s: String, x: int, y: int) -> void:
	L.text(im, s, x, y, "y0", 1)

func nota(im: Image, s: String, x: int, y: int) -> void:
	L.text(im, s, x, y, "g3", 1)

func prancha(a1: Image, a2: Image, a3: Image, b1: Image, b2: Image) -> void:
	var W := 1324
	var im: Image = L.blank(W, 2060)
	im.fill(L.C.d1)
	titulo(im, "10B - CENAS DOS 2 CHEFES CANDIDATOS (MOCKUP PARA O DONO ESCOLHER)", 14, 10)
	nota(im, "GERADO POR CÓDIGO (tools/art/make_arte_fase10b.gd), SÓ A PALETA DE 45, SEM ALFA PARCIAL NEM MODULATE. NADA GRAVADO EM ASSETS. MESMO CONTRATO DAS ARENAS: HUD EM CIMA, MEIO LIVRE, CORDAS NA MESMA GEOMETRIA.", 14, 32)
	nota(im, "LUTADORES: O VULTO E O MAGNO SÃO OS SPRITES DO JOGO. O COELHO LUTADOR E O VISITANTE SÃO SILHUETAS DE MARCAÇÃO (OS DE VERDADE SÃO DO ARTISTA DE PERSONAGENS).", 14, 42)
	var y := 62
	var X2 := 14 + 640 + 16
	# A
	titulo(im, "A - CORNÉLIO (2 FASES, NO CIRCO LUA TORTA)", 14, y)
	y += 24
	sub(im, "A1. FASE 1: A ARENA DA 10A (CAMADAS REAIS), COM O MAGNO", 14, y)
	sub(im, "A2. O MOMENTO: A LONA INTEIRA SOBE E A LUA TORTA ACENDE", X2, y)
	y += 12
	blit(im, a1, 14, y)
	blit(im, a2, X2, y)
	y += 366
	sub(im, "A3. FASE 2: O MESMO PICADEIRO SEM A LONA, COM O COELHO LUTADOR", 14, y)
	sub(im, "A3 EM 2X: A LUA TORTA NO CACHO DE BALÕES, O CABO ATÉ O CAMINHÃO, O MASTRO", X2, y)
	y += 12
	blit(im, a3, 14, y)
	blit(im, scaled(a3.get_region(Rect2i(320, 46, 320, 180)), 2), X2, y)
	y += 366
	var notes_a := [
		"A1: SEM MUDANÇA: BG, LUZES, PÚBLICO, CORDAS E FRENTE DA 10A NA ORDEM DO JOGO. O COELHO SENTADO NA CADEIRA DO MEIO.",
		"A2: A LONA SOBE COM OS GOMOS E A SANEFA DE FRISO DOURADO (A MESMA DA 10A), A DIREITA LEVANTA PRIMEIRO E MOSTRA A LUA AINDA ACENDENDO.",
		"    AS CORDAS DA LONA AINDA PRESAS NAS ROLDANAS DOS MASTROS. O COELHO PUXA A CORDA DO MASTRO. OS 2 HOLOFOTES VIRAM PARA ELE. A CARTOLA NO CHÃO (O MAGNO DENTRO).",
		"A3: DO CORRIMÃO DA ARQUIBANCADA PARA BAIXO É O FUNDO DA 10A PIXEL A PIXEL (O JOGADOR SABE QUE É O MESMO LUGAR). SAIU O QUE ERA DA LONA: TETO, PAREDE, CORTINA.",
		"    FICOU O QUE TEM PÉ: MASTROS COM OS ESTAIS ATÉ AS ESTACAS, TRELIÇA, TRAPÉZIO, PLATAFORMA, HOLOFOTES, A PLACA PRESA NAS CORRENTES, AS CORDAS ARREBENTADAS NAS ROLDANAS.",
		"    ATRÁS: TERRENO BALDIO COM OS TRAILERS (O DOS ARTISTAS NO FIM DO CORREDOR, COM A PORTA ABERTA), O CAMINHÃO LUA TORTA, O VIADUTO, A CIDADE E A CAIXA-D'ÁGUA.",
		"    NO CÉU: A LONA PEQUENA INDO EMBORA E A LUA TORTA (PAPEL E ARAME) PRESA NOS BALÕES DE LONA E AMARRADA NO GANCHO DO CAMINHÃO. LUZ: LUA QUENTE NO ALTO, HOLOFOTES NO RINGUE.",
	]
	for i in notes_a.size():
		nota(im, notes_a[i], 14, y + i * 11)
	y += notes_a.size() * 11 + 14
	# B
	titulo(im, "B - O VISITANTE (CAMPO DE VÁRZEA DO BREJO F.C.)", 14, y)
	y += 24
	sub(im, "B1. O MOMENTO: OS POSTES APAGAM EM ONDA E O DISCO PINTA O CÍRCULO", 14, y)
	sub(im, "B2. A ARENA: O RINGUE NO CÍRCULO CENTRAL, O DISCO PARADO POR CIMA", X2, y)
	y += 12
	blit(im, b1, 14, y)
	blit(im, b2, X2, y)
	y += 366
	sub(im, "B2 EM 2X: O DISCO, O MORRO, A ARQUIBANCADA DE PIJAMA, O GOL QUE VIROU POSTE", 14, y)
	sub(im, "A2 EM 2X: A LONA SUBINDO, AS CORDAS NAS ROLDANAS, A LUA ACENDENDO", X2, y)
	y += 12
	blit(im, scaled(b2.get_region(Rect2i(160, 140, 320, 180)), 2), 14, y)
	blit(im, scaled(a2.get_region(Rect2i(320, 46, 320, 180)), 2), X2, y)
	y += 366
	var notes_b := [
		"B1: OS POSTES DA RUA DO MORRO APAGAM DA CAIXA-D'ÁGUA PARA O CAMPO (OS DE CIMA JÁ APAGARAM, OS DE BAIXO AINDA ACESOS; AS JANELAS DE BAIXO TAMBÉM).",
		"    OS REFLETORES VELHOS DO CAMPO ACENDEM SOZINHOS EM VERDE. O DISCO DESCE BAIXO, A LUZ AZUL PINTA O ANEL NA GRAMA E ELE DESCE PELA ESCADINHA. O BAIRRO DE PIJAMA SE LEVANTA.",
		"B2: FRENTE: ALAMBRADO NOS 2 CANTOS (FORA DO MEIO), COM O BURACO REMENDADO; BANCO DE RESERVA COM O GARRAFÃO E A TOALHA; SACO DE BOLAS.",
		"    MEIO: O RINGUE NO CÍRCULO CENTRAL, NA GRAMA QUEIMADA EM ANEL. AS CORDAS AMARRADAS NAS TRAVES DE 2 GOLS PORTÁTEIS (ATRÁS) E EM 2 ESTACAS DE MADEIRA (NA FRENTE).",
		"    FUNDO: ARQUIBANCADA DE MADEIRA DE 3 DEGRAUS NA FRENTE DO MURO, O PLACAR PINTADO À MÃO EM 2 PÉS, OS REFLETORES VERDES NOS POSTES DE TRELIÇA.",
		"    LONGE: O MORRO COM AS CASAS APAGADAS (UMA TV AZUL AQUI E ALI), A RUA COM OS POSTES APAGADOS, A CAIXA-D'ÁGUA NO ALTO E O DISCO PARADO POR CIMA DO CAMPO.",
		"    LUZ: FRIO AZUL DO DISCO DE CIMA PARA BAIXO, VERDE DOS REFLETORES DOS LADOS; O BAIRRO ESCURO. O CAMPO É O ÚNICO LUGAR PLANO E VAZIO ONDE CABE UM DISCO.",
		"AINDA PEDE ARTISTA HUMANO: AS SILHUETAS DO COELHO LUTADOR E DO VISITANTE (SÃO SÓ MARCAÇÃO), O PANO DA LONA SUBINDO COMO ANIMAÇÃO, A LUA TORTA DE PERTO.",
	]
	for i in notes_b.size():
		nota(im, notes_b[i], 14, y + i * 11)
	y += notes_b.size() * 11 + 10
	var out: Image = im.get_region(Rect2i(0, 0, W, y))
	out.save_png(R + "docs/arte/mockups/fase10b_cenas.png")
	print("prancha: ", W, "x", y)
