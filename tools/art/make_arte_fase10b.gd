extends SceneTree
## Fase 10b (Diretor de Arte): ARTE FINAL (placeholder gerado por código) de cenário e peças do chefe CORNÉLIO
## (docs/fases/fase10b-design.md §2, §8, §10.1, §13 [ART]). Sai do modo mockup: grava os PNGs em assets/ e os ids em
## tools/art/fase10b_pecas.json (o manifest NÃO é mexido aqui; quem registra é o UI/UX). Tudo original, só a paleta de 45
## (pixel_lib.gd), sem alfa parcial (luz = andar na rampa com dither), sem modulate. NÃO mexe nas camadas da 10a.
## Grava:
##   chave_mundial/arena_noite_mundial_lona_sobe.png   a VIRADA: a lona inteira sobe (7 quadros 640x360, no lugar do _bg)
##   chave_mundial/arena_noite_mundial_f2_*.png        a ARENA DA FASE 2 (o picadeiro sem a lona): bg, crowd_back e
##                                                     crowd_front de 2 quadros, ropes_side, luzes da placa, a LUA TORTA
##                                                     acendendo/apagando (recorte) e a LUA DE VERDADE de volta (recorte)
##   chave_mundial/world_lua_real.png                  a lua de verdade solta (sai da cartola e sobe)
##   chave_mundial/cards/world_card_*.png              as CARTAS do coelho: verso, 6 golpes e o risco do plano B
##   chave_mundial/trophy_world_cartola*.png           troféu cartola_lua (normal e raro)
##   chave_mundial/comic/comic_w3*.png                 página 3 do álbum (normal e rara)
##   menu/menu_item_lua_torta.png                      marco do menu (a camada lua_torta da parede.json)
##   ui/icon_style_world_lua_torta.png                 ícone do estilo world_lua_torta
##   docs/arte/mockups/fase10b_pecas.png               prancha de conferência
## A cena B (O Visitante) saiu deste arquivo: está guardada no commit a1faa5d9 e na prancha fase10b_cenas.png.
## Rodar headless de uma pasta temporária com project.godot vazio (não importa o projeto):
##   godot --headless --path <tmp_vazio> --script <repo>/tools/art/make_arte_fase10b.gd -- <repo> [--no-assets]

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
const LUA := Vector2(522, 100)       # a Lua Torta (centro do crescente)
const LUA_REAL := Vector2(70, 84)     # onde a lua de verdade volta para o céu
const FAR_LONA := Vector2i(150, 64)   # a lona pequena indo embora
const HOR_A := 160

var R := ""
var OUT := ""
var MOCK := ""
var NO_ASSETS := false
var L
var CHECKS: Array = []
var META := {}
var F := {}
var ORIG: Image
var CB: Array = []
var FRONT: Array = []
var ROPES: Image
var LUZ: Array = []
var RABBIT_SIT: Image
var PLAYER: Image
var MAGNO: Image

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	R = args[0].replace("\\", "/").trim_suffix("/") + "/"
	NO_ASSETS = args.has("--no-assets")
	OUT = R + SP
	MOCK = R + "docs/arte/mockups/"
	L = load(R + "tools/art/pixel_lib.gd").new()
	var cm := R + SP + "chave_mundial/arena_noite_mundial_"
	ORIG = load_png(cm + "bg.png")
	var cbs := load_png(cm + "crowd_back.png")
	var fs := load_png(cm + "crowd_front.png")
	var lz := load_png(cm + "luzes.png")
	for f in 2:
		CB.append(cbs.get_region(Rect2i(640 * f, 0, 640, 100)))
		FRONT.append(fs.get_region(Rect2i(640 * f, 0, 640, 48)))
		LUZ.append(lz.get_region(Rect2i(132 * f, 0, 132, 122)))
	ROPES = load_png(cm + "ropes_side.png")
	RABBIT_SIT = load_png(R + SP + "opponents/night_w1/night_w1_rabbit.png").get_region(Rect2i(0, 0, 32, 56))
	PLAYER = load_png(R + SP + "fight/fight_player_idle_disc.png").get_region(Rect2i(0, 0, 112, 104))
	MAGNO = load_png(R + SP + "opponents/night_w1/night_w1_idle.png").get_region(Rect2i(0, 0, 128, 136))
	make_tent()
	make_f2()
	make_lona_sobe()
	make_cards()
	make_trophies()
	make_comics()
	make_menu()
	make_style_icon()
	make_passive_icon()
	paleta_check()
	if not NO_ASSETS:
		var f := FileAccess.open(R + "tools/art/fase10b_pecas.json", FileAccess.WRITE)
		f.store_string(JSON.stringify(META, "\t", true))
		f.close()
	prancha()
	for c in CHECKS:
		print(c)
	print("10b: ", META.size(), " peças", " (não gravadas)" if NO_ASSETS else "")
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
			var up: bool = y == 0 or ref.get_pixel(x, y - 1).a == 0.0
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
	blit(im, LUZ[0], 254, 110)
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
		glow(img, LUA, 5.0, 96.0, 0.55 * moon_k, 1.15)

func real_moon(img: Image, c: Vector2, r := 11.0) -> void:
	## a LUA DE VERDADE: disco frio (creme e branco), luz de cima/esquerda, mares e crateras pontilhados, sem contorno
	## (é luz, não objeto), 1 px de borda g2 no lado da sombra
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

## Tudo o que fica ATRÁS da lona: céu, cidade, terreno, trailers, caminhão, a Lua Torta no cacho de balões com o cabo
## até o gancho do caminhão, e os estais dos mastros (do lado de fora da lona, então ficam atrás dela).
## moon_k = quanto a Lua Torta está acesa; far_l = a lona pequena indo embora no céu; real = a lua de verdade de volta.
func sky_layer(moon_k: float, far_l: bool, real: bool) -> Image:
	var img: Image = L.blank(640, 360)
	a_sky(img, moon_k)
	if real:
		glow(img, LUA_REAL, 12.0, 46.0, 0.6, 1.0)
		real_moon(img, LUA_REAL)
	if far_l:
		far_lona(img, FAR_LONA.x, FAR_LONA.y)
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
	# a Lua Torta está sempre lá (acesa ou não), amarrada no gancho do caminhão
	curve(img, sag_pts(LUA + V(4, 23), V(578, 139), 10.0, 30), "g1")
	lua_torta(img, moon_k)
	# estais: os cabos que seguram os mastros de pé, esticados até as estacas atrás da arquibancada
	for q in [[206, 20], [206, 112], [434, 620], [434, 528]]:
		L.line(img, q[0], 48, q[1], 190, "g0")
	return img

## O fundo da 10a continua do corrimão da arquibancada para baixo, pixel a pixel; no corredor da entrada dos artistas
## (onde era a cortina) o picadeiro, a serragem, o palquinho e a escadinha; as cabeceiras de madeira da arquibancada.
## cold = o luar frio da janela de lona ainda pintado na arquibancada (só enquanto a janela está no lugar);
## warm_k = a luz quente da Lua Torta (do alto, à direita) caindo na arquibancada da direita e na serragem
func below_cut(img: Image, cold := true, warm_k := 0.0) -> void:
	var src: Image = ORIG if cold else orig_sem_luar()
	for x in 640:
		for y in range(cut_a(x), 360):
			img.set_pixel(x, y, src.get_pixel(x, y))
	if warm_k > 0.0:
		var below := func(x: int, y: int) -> bool: return y >= cut_a(x) and y < CANVAS_TOP
		beam(img, V(505, 120), V(456, 262), 10.0, 42.0, 0.42 * warm_k, below)
		beam(img, V(505, 120), V(494, 250), 5.0, 24.0, 0.30 * warm_k, below)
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
	for ex in [266, 371]:
		var yt := int(round(row_y(0, ex))) - 7
		L.R(img, ex, yt, 4, 240 - yt, "ink")
		L.R(img, ex + 1, yt + 1, 2, 238 - yt, "br1")
		P(img, ex + 1, yt + 1, "br2")

## o _bg da 10a SEM o facho de luar da janela (c_beam_cold do gerador da 10a): dentro do facho, cada pixel que o luar
## esfriou (b0/b1/g1) volta para a cor da madeira/sombra que a vizinhança fora do facho mostra
var _ORIG_SL: Image
func in_cold(x: int, y: int) -> bool:
	var a := V(56, 158)
	var b := V(150, 226)
	var ax := b - a
	var ln := ax.length()
	var dir := ax / ln
	var v := Vector2(x, y) - a
	var t := v.dot(dir) / ln
	if t < 0.0 or t > 1.0:
		return false
	return absf(v.dot(Vector2(-dir.y, dir.x))) / lerpf(10.0, 34.0, t) < 1.0

func orig_sem_luar() -> Image:
	if _ORIG_SL:
		return _ORIG_SL
	_ORIG_SL = ORIG.duplicate()
	var back := {"b0": ["ink", "d1"], "b1": ["d2", "br0"], "g1": ["br1"]}
	for y in range(150, 262):
		for x in range(0, 200):
			if not in_cold(x, y):
				continue
			var c: Color = ORIG.get_pixel(x, y)
			for k in back:
				if c == L.C[k]:
					var opts: Array = back[k]
					var best: String = opts[0]
					var bn := -1
					for o in opts:
						var n := 0
						for dy in range(-3, 4):
							for dx in range(-6, 7):
								var q: Color = ORIG.get_pixel(clampi(x + dx, 0, 639), clampi(y + dy, 0, 359))
								if q == L.C[o]:
									n += 1
						if n > bn:
							bn = n
							best = o
					_ORIG_SL.set_pixel(x, y, L.C[best])
					break
	return _ORIG_SL

## o que tem pé (mastros e o que está preso neles), desenhado só acima do corte. att = deslocamento da lona por coluna
## (Callable x -> d) enquanto ela ainda segura as amarras; inválido = a fase 2 (amarras arrebentadas).
func rig_over(img: Image, moon_k: float, att := Callable(), placa := 0) -> void:
	var fg: Image = L.blank(640, 360)
	a_rig(fg, att, placa)
	for y in 360:
		for x in 640:
			if y < cut_a(x):
				var c := fg.get_pixel(x, y)
				if c.a > 0.0:
					img.set_pixel(x, y, c)
	# luz da Lua Torta: borda quente no lado direito do mastro da direita (o que está de frente para ela)
	if moon_k > 0.0:
		for y in range(48, cut_a(436)):
			if bayer(436, y) < 0.5 * moon_k:
				P(img, 436, y, "y0")

func a_fase2_bg(moon_k: float, far_l: bool, real: bool, placa := 0) -> Image:
	var img := sky_layer(moon_k, far_l, real)
	below_cut(img, false, moon_k)
	rig_over(img, moon_k, Callable(), placa)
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

func a_rig(img: Image, att: Callable, placa: int) -> void:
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
		# roldana no alto, onde a lona corre
		L.ellipse(img, mx + 0.5, 50.5, 4.0, 4.0, "ink")
		L.ellipse(img, mx + 0.5, 50.5, 2.5, 2.5, "st2")
	for y in [62, 66]:
		L.R(img, 206, y, 228, 1, "st1")
	for x in range(206, 434, 8):
		L.line(img, x, 62, x + 4, 66, "st0")
		L.line(img, x + 4, 66, x + 8, 62, "st0")
	pennants(img, Vector2(206, 74), Vector2(434, 74), 14.0)
	if att.is_valid():
		# a lona ainda segura as amarras: as mesmas linhas da 10a, com a ponta subindo junto com o pano
		for gx in [0, 120]:
			L.line(img, 206, 50, gx, int(128 - att.call(gx)), "g0")
		for gx in [640, 520]:
			L.line(img, 434, 50, gx, int(128 - att.call(mini(gx, 639))), "g0")
		L.line(img, 206, 90, 0, int(132 - att.call(0)), "ink")
		L.line(img, 434, 90, 640, int(132 - att.call(639)), "ink")
		pennants(img, Vector2(203, 80), Vector2(0, 118 - att.call(0)), 8.0)
		pennants(img, Vector2(437, 80), Vector2(640, 118 - att.call(639)), 8.0)
	else:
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
		# os varais de bandeirola das laterais, soltos da lona, caídos ao longo do mastro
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
	# a placa CIRCO LUA TORTA continua pendurada na treliça pelas 2 correntes (placa = quadro das lampadinhas da 10a)
	for cx in [262, 378]:
		for y in range(67, 112):
			if y % 2 == 0:
				P(img, cx, y, "g0")
	img.blit_rect(LUZ[placa], Rect2i(0, 2, 132, 32), Vector2i(254, 112))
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

func ol(src: Image, c = "ink") -> Image:
	var o: Image = L.outlined(src, c)
	var out: Image = L.blank(src.get_width(), src.get_height())
	out.blit_rect(o, Rect2i(1, 1, src.get_width(), src.get_height()), Vector2i.ZERO)
	return out

func cat_stamp(img: Image, x: int, y: int, c := "r2") -> void:
	pmap(img, x, y, ["#...#", "##.##", "#####", "#.#.#", ".###."], {"#": c})

## caixa (x, y, w, h) que cobre todos os pixels diferentes entre as imagens
func diff_box(ims: Array) -> Rect2i:
	var a: Image = ims[0]
	var x0 := 9999
	var y0 := 9999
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

# ================================================================== 1. A LONA (para subir)
## A lona inteira como ela é na 10a (teto de gomos, sanefa, parede, janela amarrada, entrada com a cortina e a moldura de
## lampadinhas), SEM o que tem pé: mastros, treliça, trapézio, plataforma, escada, holofotes e os fachos, placa e correntes,
## amarras e bandeirolas. Onde essas coisas estavam, o pano é refeito com as mesmas fórmulas do gerador da 10a.
var TENT: Image

func tent_proc() -> Image:
	var img: Image = L.blank(640, 360)
	var apex := Vector2(320, -70)
	for y in range(46, 132):
		for x in 640:
			var v := Vector2(x, y) - apex
			var ang := atan2(v.x, v.y) / 0.075 + 100.0
			var s := int(floor(ang))
			var t := float(y - 46) / 86.0
			var warm := clampf(1.0 - absf(x - 320) / 380.0, 0.0, 1.0)
			var lv := t * 2.4 * (0.5 + 0.5 * warm)
			var c := rampc(["ink", "r0", "r1", "r2"], lv, x, y) if s % 2 == 0 else rampc(["ink", "d1", "g0", "g1"], lv, x, y)
			var fr := ang - s
			if fr * v.length() * 0.075 < 1.0:
				c = "ink"
			elif fr * v.length() * 0.075 < 2.0 and t > 0.4:
				c = rampc(["ink", "r0", "r1", "r2", "r3"], lv + 0.6, x, y) if s % 2 == 0 else rampc(["ink", "d1", "g0", "g1", "g2"], lv + 0.6, x, y)
			P(img, x, y, c)
	for y in range(130, 240):
		for x in 640:
			var c := "d1" if (x / 22) % 2 == 0 else "ink"
			if (x / 22) % 2 == 0 and bayer(x, y) < 0.25:
				c = "b0"
			P(img, x, y, c)
	for x in range(0, 640, 22):
		for y in range(134, 240, 6):
			P(img, x, y, "g0")
	L.R(img, 0, 126, 640, 2, "y0")
	for x in 640:
		var u := float(x % 16) - 7.5
		var dp := int(round(sqrt(maxf(0.0, 64.0 - u * u)) * 0.8))
		var warm := clampf(1.0 - absf(x - 320) / 360.0, 0.0, 1.0)
		for y in range(128, 129 + dp):
			P(img, x, y, rampc(["r0", "r1", "r2"] if (x / 16) % 2 == 0 else ["g0", "g1", "g2"], 0.4 + warm * 1.4 + (0.5 if y == 128 else 0.0), x, y))
		P(img, x, 129 + dp, "ink")
		if x % 16 == 8:
			P(img, x, 129 + dp + 1, "y0")
			P(img, x, 129 + dp + 2, "y1")
	return img

func in_beam(x: int, y: int, a: Vector2, b: Vector2, w0: float, w1: float) -> bool:
	var ax := b - a
	var ln := ax.length()
	var dir := ax / ln
	var v := Vector2(x, y) - a
	var t := v.dot(dir) / ln
	if t < -0.05 or t > 1.0:
		return false
	return absf(v.dot(Vector2(-dir.y, dir.x))) <= lerpf(w0, w1, clampf(t, 0.0, 1.0)) + 1.5

func rig_mask() -> Image:
	var m: Image = L.blank(640, 360)
	for mx in [206, 434]:
		L.R(m, mx - 5, 44, 11, 200, "white")
		L.R(m, mx - 8, 234, 17, 9, "white")
	L.R(m, 204, 60, 233, 9, "white")
	for gx in [0, 120]:
		for o in [-1, 0, 1]:
			L.line(m, 206, 50 + o, gx, 128 + o, "white")
	for gx in [640, 520]:
		for o in [-1, 0, 1]:
			L.line(m, 434, 50 + o, gx, 128 + o, "white")
	for o in [-1, 0, 1]:
		L.line(m, 206, 90 + o, 0, 132 + o, "white")
		L.line(m, 434, 90 + o, 640, 132 + o, "white")
	for pe in [[Vector2(206, 74), Vector2(434, 74), 14.0], [Vector2(203, 80), Vector2(0, 118), 8.0], [Vector2(437, 80), Vector2(640, 118), 8.0]]:
		var a: Vector2 = pe[0]
		var b: Vector2 = pe[1]
		var n := int(a.distance_to(b))
		for i in n + 1:
			var t := float(i) / n
			var p := a.lerp(b, t) + Vector2(0, pe[2] * 4.0 * t * (1.0 - t))
			L.R(m, int(p.x) - 5, int(p.y) - 2, 11, 10, "white")
	L.R(m, 293, 65, 54, 42, "white")       # trapézio
	L.R(m, 174, 86, 36, 18, "white")       # plataforma
	L.R(m, 182, 100, 15, 140, "white")     # escada de corda
	L.R(m, 200, 143, 26, 19, "white")      # holofotes
	L.R(m, 414, 143, 26, 19, "white")
	L.R(m, 252, 108, 136, 38, "white")     # placa
	L.R(m, 260, 65, 5, 48, "white")        # correntes
	L.R(m, 376, 65, 5, 48, "white")
	for hp in [[212, 150, 1], [428, 150, -1]]:
		var a := Vector2(hp[0] + hp[2] * 6, hp[1] + 4)
		var b := Vector2(320 - hp[2] * 10, 300)
		for y in range(140, 250):
			for x in range(140, 500):
				if in_beam(x, y, a, b, 3.0, 70.0):
					P(m, x, y, "white")
	return m

func tent_bot(x: int) -> int:
	## onde a lona some atrás da arquibancada (no corredor da entrada, no alto do palquinho)
	return 226 if (x > 268 and x < 372) else cut_a(x)

func make_tent() -> void:
	var tp := tent_proc()
	var m := rig_mask()
	TENT = L.blank(640, 360)
	for x in 640:
		for y in range(46, tent_bot(x)):
			var c := ORIG.get_pixel(x, y)
			var keep := y < 140    # teto e sanefa: os pixels da 10a, menos onde tinha coisa de pé
			if x >= 22 and x < 89 and y < 180:
				keep = true        # janela de lona amarrada
			if x >= 268 and x < 372 and y >= 140:
				keep = true        # entrada dos artistas: cortina, bandô e a moldura de lampadinhas
			if m.get_pixel(x, y).a > 0.0 or not keep:
				c = tp.get_pixel(x, y)
			if c.a > 0.0:
				TENT.set_pixel(x, y, c)

## A lona como TECIDO: ela é puxada para cima pelos pontos de amarra (as 4 cordas das roldanas, os 2 mastros e o meio,
## onde a cortina está costurada). Entre dois pontos o pano fica para trás e faz BARRIGA (a bainha em festão); o vento
## passa uma onda pelo pano (os gomos ondulam); perto de cada ponto o pano se junta em DOBRAS que sobem até ele; o lado
## da barriga virado para os holofotes clareia e o outro escurece; quanto mais alto, mais longe da luz, mais escuro.
const LIFT_PTS := [-60, 70, 150, 206, 320, 434, 490, 580, 700]

func lift_col(D: float) -> Callable:
	## quanto a coluna x subiu (sem a onda): a direita sobe primeiro (o lado da corda do coelho) + a barriga entre as amarras
	return func(x: float) -> float:
		if D <= 0.0:
			return 0.0
		var base := D * (0.78 + 0.44 * x / 640.0)
		var S := minf(0.24 * D, 17.0)
		var fe := 0.0
		for i in LIFT_PTS.size() - 1:
			var a: float = LIFT_PTS[i]
			var b: float = LIFT_PTS[i + 1]
			if x >= a and x < b:
				fe = sin(PI * (x - a) / (b - a))
				fe = fe * fe * (1.15 if (b - a) > 100 else 0.8)
				break
		return maxf(0.0, base - S * fe)

func wave(D: float, x: float, y: float) -> float:
	## a onda do vento correndo pelo pano (cresce enquanto ele sobe)
	var A := minf(2.6, D / 14.0)
	return A * sin(x * 0.045 + y * 0.10 - D * 0.23) + A * 0.5 * sin(x * 0.11 - y * 0.05 + D * 0.4)

## desenha o pano; devolve a bainha (y da borda de baixo, por coluna; -1 = já sumiu)
func tent_draw(img: Image, D: float) -> Array:
	var dc := lift_col(D)
	var dark := clampf((D - 30.0) / 220.0, 0.0, 0.45)
	var hem := []
	for x in 640:
		var tb := tent_bot(x)
		var cut := cut_a(x)
		var d0: float = dc.call(float(x))
		var sl: float = (dc.call(float(x + 2)) - dc.call(float(x - 2))) * 0.25
		var yb := -1
		for y in range(46, cut):
			var dd := d0 + wave(D, x, y)
			var sy := int(round(y + dd))
			if sy >= tb:
				yb = y
				break
			if sy < 46:
				continue
			var c := TENT.get_pixel(x, sy)
			if c.a == 0.0:
				continue
			# a barriga do pano: lado virado para a luz clareia, o outro escurece; a onda também faz luz e sombra
			var s := sl + (wave(D, x + 1, y) - wave(D, x - 1, y)) * 0.35
			if s > 0.45 and bayer(x, y) < minf(0.7, s - 0.2):
				c = L.shade(c, 1)
			elif s < -0.45 and bayer(x, y) < minf(0.7, -s - 0.2):
				c = L.shade(c, -1)
			if dark > 0.0 and bayer(x + 1, y) < dark:
				c = L.shade(c, -1)
			img.set_pixel(x, y, c)
		var hidden := yb == -1      # a bainha ainda está atrás da arquibancada
		if hidden:
			yb = cut
		hem.append(yb)
		# bainha: o cordão escuro e a luz quente que vem de baixo
		if not hidden and yb > 47:
			P(img, x, yb - 1, "ink")
			P(img, x, yb - 2, "y0" if (x % 6) < 3 else "br2")
			if yb < cut:
				P(img, x, yb, "ink" if x % 4 else "g0")
	# dobras: o pano se junta em cada ponto de amarra (vincos escuros com o fio de luz ao lado, subindo até o ponto)
	if D > 0.0:
		for lp in LIFT_PTS:
			if lp < 0 or lp > 639:
				continue
			var L_ := 8.0 + minf(0.24 * D, 17.0) * 1.6
			for o in [-14, -8, -3, 3, 8, 14]:
				var x0: int = clampi(lp + o, 0, 639)
				if hem[x0] < 50:
					continue
				var p0 := V(x0, hem[x0] - 2)
				var p1 := V(lp + o * 0.25, hem[x0] - 2 - L_ * (1.0 - absf(o) / 22.0))
				var n := int(p0.distance_to(p1))
				for i in n:
					var q := p0.lerp(p1, float(i) / maxf(n, 1))
					var qx := int(round(q.x))
					var qy := int(round(q.y))
					if qx < 0 or qx > 638 or qy < 46 or hem[qx] < 0 or qy >= hem[qx] - 2:
						continue
					if i % 5 == 4 and absi(o) > 10:
						continue
					shd(img, qx, qy, -1)
					shd(img, qx + (1 if o < 0 else -1), qy, 1)
	return hem

## a VIRADA: quadro 0 = o _bg da 10a pixel a pixel; 1..5 a lona sobe; 6 = o _bg da fase 2 com a Lua Torta APAGADA
func lona_frame(D: float, k: int) -> Image:
	var img := sky_layer(0.0, false, false)
	# o luar da janela só cai na arquibancada enquanto a janela (que sobe com a lona) ainda está perto do lugar
	below_cut(img, k <= 2, 0.0)
	var dc := lift_col(D)
	var hem := tent_draw(img, D)
	var att := func(x: int) -> float: return dc.call(float(x))
	# cordas da lona: das roldanas até a bainha (são elas que puxam o pano)
	for q in [[206, 70], [206, 150], [434, 490], [434, 580]]:
		var hx: int = q[1]
		var hy: int = hem[hx] - 2
		if hy > 56:
			curve(img, [V(q[0], 52), V(hx, hy)], "cream", func(x, y): return y < cut_a(x))
	rig_over(img, 0.0, att if k <= 3 else Callable())
	# vento: riscos subindo no vão que abriu, e pedacinhos de serragem e bandeirola voando
	var rng := RandomNumberGenerator.new()
	rng.seed = 55 + k
	for i in 30 + k * 8:
		var x := rng.randi_range(0, 639)
		var top := maxi(48, int(hem[x]) + 3)
		var bot := cut_a(x) - 4
		if top >= bot:
			continue
		var y := rng.randi_range(top, bot)
		var c := "g1" if i % 3 else "cream"
		for j in rng.randi_range(3, 6):
			if y - j > top:
				P(img, x + (j / 3), y - j, c)
		if i % 7 == 0:
			P(img, x + 2, y - 8, ["r2", "y1", "b2"][i % 3])
	return img

func make_lona_sobe() -> void:
	var frames := [ORIG.duplicate()]
	var Ds := [9.0, 24.0, 46.0, 78.0, 122.0]
	for i in Ds.size():
		frames.append(lona_frame(Ds[i], i + 1))
	frames.append(F2BG0)
	for i in frames.size():
		check_hud(frames[i], "lona_sobe q%d" % i)
	save_sheet("arena_noite_mundial_lona_sobe", "chave_mundial/arena_noite_mundial_lona_sobe.png", frames, 0.0,
		{"pos": [0, 0], "anim": {"antes": [0], "sobe": [1, 2, 3, 4, 5, 6], "depois": [6]},
		"note": "Fase 10b: a VIRADA do Cornélio (between.turn_s): A LONA INTEIRA SOBE. Usar NO LUGAR do _bg (como ginasio_rua9_lights), com o _crowd_back, o _crowd_front e o _ropes_side da 10a por cima. Quadro 0 = arena_noite_mundial_bg pixel a pixel; 1..5 = o pano (teto de gomos, sanefa, parede, janela, cortina da entrada) subindo inteiro, a direita primeiro, ondulando; a bainha pega a luz quente dos holofotes; as amarras e as bandeirolas das laterais sobem junto (1..3) e arrebentam (4..5); as cordas creme das roldanas puxam o pano; vento e pedacinhos voando no vão que abre. O pano é tecido: as amarras puxam por pontos (as 4 cordas, os 2 mastros e o meio, onde a cortina está costurada), entre eles ele faz barriga (bainha em festão), o vento passa uma onda pelos gomos e perto de cada amarra o pano junta em dobras. O luar frio da janela na arquibancada some a partir do quadro 3 (a janela subiu com a lona). Fica de pé o que tem pé: mastros, treliça, trapézio, plataforma, escada, holofotes, a placa nas correntes. Quadro 6 = arena_noite_mundial_f2_bg com a Lua Torta APAGADA (a lona pequena já indo embora no céu). Ritmo: turn_s 5,0 (1ª vez): o Magno sugado pela cartola (pose do Artista) ~1,5 s no quadro 0, depois 1..6 a 0,25 s cada, aí a Lua Torta acende (arena_noite_mundial_f2_lua_torta, anim acendendo) e no fim TROCAR as 4 camadas pelas arena_noite_mundial_f2_* (o quadro 6 é igual ao f2_bg com a lua apagada, então a troca não pula). turn_s_short 2,0: 0,1 s por quadro. A corda que o coelho puxa (da pata até a roldana da esquerda, 209,54) é da pose dele (Artista) ou uma linha creme da UI. Só tela: a luta é a mesma."})

# ================================================================== 2. A ARENA DA FASE 2 (o picadeiro sem a lona)
var F2BG0: Image
var F2BG1: Image

## luz da Lua Torta (no alto, à direita): a borda de cima e a da direita de cada figura sobem 1 degrau, pontilhado
func lua_rim(src: Image, ox: int, oy: int) -> Image:
	var out: Image = src.duplicate()
	var w := src.get_width()
	var h := src.get_height()
	for y in h:
		for x in w:
			var c := src.get_pixel(x, y)
			if c.a == 0.0 or c == L.C.ink:
				continue
			var up: bool = y == 0 or src.get_pixel(x, y - 1).a == 0.0 or src.get_pixel(x, y - 1) == L.C.ink
			var rt: bool = x == w - 1 or src.get_pixel(x + 1, y).a == 0.0 or src.get_pixel(x + 1, y) == L.C.ink
			if (up or rt) and bayer(x + ox, y + oy) < 0.55:
				out.set_pixel(x, y, L.shade(c, 1))
	return out

## o CACHORRO DO CIRCO acordou: sentado no baú, olhando a Lua Torta (0) e uivando para ela (1). 24x18, pés na linha 17.
func dog_awake(f: int) -> Image:
	var im: Image = L.blank(24, 18)
	L.ellipse(im, 8.0, 13.5, 5.5, 3.8, "g3")          # anca
	L.R(im, 1, 13, 3, 2, "g3")                        # rabo enrolado
	P(im, 1, 12, "g3")
	L.ellipse(im, 11.5, 10.0, 4.2, 5.5, "g3")         # peito
	L.ellipse(im, 6.5, 12.5, 2.2, 1.6, "br1")         # mancha
	L.R(im, 12, 11, 2, 6, "g3")                       # pata da frente
	L.R(im, 12, 16, 4, 1, "white")
	var hy := 5.0 if f == 0 else 4.0
	L.ellipse(im, 14.0, hy, 3.6, 3.0, "g3")           # cabeça
	if f == 0:
		L.ellipse(im, 18.0, hy - 1.2, 2.6, 1.5, "g3")  # focinho para a lua
	else:
		L.ellipse(im, 17.0, hy - 2.4, 1.6, 2.4, "g3")  # focinho para cima (uivando)
	vol_shade(im)
	L.R(im, 10, 4, 2, 5, "br1")                       # orelha caída, marrom
	P(im, 11, 9, "br0")
	for i in 7:                                        # gola de babado
		P(im, 9 + i, 8 if i % 2 == 0 else 9, "y1" if i % 2 else "r2")
	P(im, 15, int(hy) - 1, "ink")                      # olho
	if f == 0:
		P(im, 20, int(hy) - 2, "ink")                  # nariz
	else:
		P(im, 18, int(hy) - 4, "ink")
		P(im, 18, int(hy) - 1, "r1")                   # boca aberta
		P(im, 19, int(hy) - 1, "ink")
	var o := ol(im)
	if f == 1:
		for q in [[21, 0], [22, 1], [22, 3], [21, 4]]:   # o uivo
			P(o, q[0], q[1], "g2")
	return o

func make_f2() -> void:
	F2BG1 = a_fase2_bg(1.0, true, false)
	F2BG0 = a_fase2_bg(0.0, true, false)
	check_hud(F2BG1, "f2_bg")
	save_sheet("arena_noite_mundial_f2_bg", "chave_mundial/arena_noite_mundial_f2_bg.png", [F2BG1], 0.0,
		{"pos": [0, 0], "coelho_seat": {"chair_x0": COELHO_CHAIR_X, "floor_y": COELHO_FLOOR, "seat_top_y": COELHO_FLOOR - 11,
			"rabbit_sprite": "night_w1_rabbit", "rabbit_pos": [COELHO_CHAIR_X + 8, COELHO_FLOOR],
			"draw": "o mesmo lugar da 10a (a cadeira do meio continua no _bg): na derrota do vulto na fase 2 o coelho volta a sentar ali"},
		"note": "Fase 10b: ARENA DA FASE 2 do Cornélio: o MESMO picadeiro do Circo Lua Torta, SEM A LONA. Do corrimão da arquibancada para baixo é o arena_noite_mundial_bg pixel a pixel (ringue, serragem, arquibancada, baús, as 3 cadeiras); no corredor da entrada, sem a cortina, o picadeiro e o palquinho; o luar frio da janela saiu da arquibancada (não há mais janela) e a luz quente da Lua Torta cai do alto à direita na arquibancada da direita (some junto com ela: está no recorte f2_lua_torta). Ficou o que tem pé: mastros com os estais até as estacas, treliça, bandeirolas do meio, trapézio, plataforma e escada, holofotes, a placa nas correntes; as cordas da lona arrebentadas nas roldanas e as bandeirolas das laterais caídas. Atrás: o terreno baldio com os trailers (o dos artistas no fim do corredor, porta aberta), o caminhão LUA TORTA, o viaduto, a cidade e a caixa-d'água; no céu a lona pequena indo embora e a LUA TORTA (papel e arame) no cacho de balões de lona, amarrada no gancho do caminhão, ACESA (é assim na luta). Mesmas camadas e posições das outras arenas (_bg 0,0; _crowd_back 0,180; _crowd_front 0,312; _ropes_side 0,196); lona y 262..342, chão livre x 200..440, pés em y 318. Trocar as 4 camadas da 10a por estas no fim da virada (ver arena_noite_mundial_lona_sobe)."})
	# a Lua Torta acendendo e apagando: recorte na posição exata (tudo que a luz dela muda: o céu, o halo, o mastro da
	# direita, o caminhão)
	var ks := [0.0, 0.3, 0.62, 1.0, 0.82]
	var full := []
	for k in ks:
		full.append(F2BG1 if k == 1.0 else (F2BG0 if k == 0.0 else a_fase2_bg(k, true, false)))
	var box := diff_box(full)
	var lf := []
	for im in full:
		lf.append((im as Image).get_region(box))
	save_sheet("arena_noite_mundial_f2_lua_torta", "chave_mundial/arena_noite_mundial_f2_lua_torta.png", lf, 0.0,
		{"pos": [box.position.x, box.position.y], "anim": {"apagada": [0], "acendendo": [0, 1, 2, 3], "acesa": [3], "pisca": [3, 3, 4, 3], "apagando": [3, 2, 1, 0]},
		"note": "Fase 10b: a LUA TORTA (a lua falsa: lanterna de papel e arame no cacho de balões) ACENDENDO e APAGANDO, com o halo no céu, a borda quente no mastro da direita e a luz no caminhão. Recorte na posição exata, logo acima do arena_noite_mundial_f2_bg (e de qualquer quadro 6 da lona_sobe) e abaixo do _crowd_back. 0 apagada (papel pardo), 1 o arame pega, 2 meio, 3 ACESA (= o f2_bg), 4 um pouco mais fraca (para piscar devagar na luta: anim pisca a 2 qps, opcional). Virada: acendendo a ~0,3 s por quadro (0,15 s no turn_s_short). Vitória do vulto: apagando (0,25 s por quadro), depois a lua de verdade (world_lua_real) sai da cartola e sobe até arena_noite_mundial_f2_lua_real.sky_pos, e aí entra o quadro 1 do f2_lua_real. Sem modulate."})
	# a lua de verdade de volta ao céu
	var real := a_fase2_bg(0.0, true, true)
	var rb := diff_box([F2BG0, real])
	if rb.intersects(box):
		CHECKS.append("ERRO: o recorte da lua de verdade encosta no da Lua Torta")
	save_sheet("arena_noite_mundial_f2_lua_real", "chave_mundial/arena_noite_mundial_f2_lua_real.png", [F2BG0.get_region(rb), real.get_region(rb)], 0.0,
		{"pos": [rb.position.x, rb.position.y], "sky_pos": [int(LUA_REAL.x), int(LUA_REAL.y)], "anim": {"sem": [0], "voltou": [1]},
		"note": "Fase 10b: a LUA DE VERDADE de volta ao céu (fim da vitória do vulto): recorte na posição exata, acima do f2_bg e abaixo do _crowd_back. 0 = o céu sem ela (= o f2_bg), 1 = a lua fria no lugar com o halo pontilhado. Entra quando o world_lua_real chega em sky_pos (centro da lua). Não encosta no recorte da Lua Torta."})
	var lr := []
	for f in 2:
		var im: Image = L.blank(26, 26)
		real_moon(im, V(13, 13))
		if f == 1:
			for q in [[2, 4], [23, 7], [4, 22], [22, 21]]:
				P(im, q[0], q[1], "white")
				for d in [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]:
					P(im, q[0] + d.x, q[1] + d.y, "g3")
		lr.append(im)
	save_sheet("world_lua_real", "chave_mundial/world_lua_real.png", lr, 6.0,
		{"pivot": [13, 13], "anim": {"brilha": [0, 1]},
		"note": "Fase 10b: a LUA DE VERDADE solta, 26x26, pivô no centro (13,13): o coelho tira da cartola e ela sobe até arena_noite_mundial_f2_lua_real.sky_pos (~0,8 s, em posição inteira); quadro 1 com 4 brilhinhos (piscar em laço enquanto sobe). Ao chegar, some e entra o quadro 1 do f2_lua_real. Por cima dos lutadores (z 340), abaixo do HUD."})
	# lampadinhas da placa (a placa continua pendurada): as mesmas da 10a correndo
	var pl1 := a_fase2_bg(1.0, true, false, 1)
	var lb := diff_box([F2BG1, pl1])
	if lb.intersects(box):
		CHECKS.append("ERRO: o recorte das lampadinhas encosta no da Lua Torta")
	save_sheet("arena_noite_mundial_f2_luzes", "chave_mundial/arena_noite_mundial_f2_luzes.png", [F2BG1.get_region(lb), pl1.get_region(lb)], 3.0,
		{"pos": [lb.position.x, lb.position.y], "anim": {"pisca": [0, 1]},
		"note": "Fase 10b (opcional): as LAMPADINHAS da placa CIRCO LUA TORTA correndo, como na 10a (sem a moldura da entrada, que subiu com a lona). Recorte exato acima do f2_bg; quadro 0 = f2_bg. Laço a 3 qps."})
	# público: o mesmo, com a borda pegando a luz da Lua Torta
	var cb := []
	for f in 2:
		cb.append(lua_rim(CB[f], 0, CROWD_Y))
	save_sheet("arena_noite_mundial_f2_crowd_back", "chave_mundial/arena_noite_mundial_f2_crowd_back.png", cb, 4.0,
		{"pos": [0, CROWD_Y], "note": "Fase 10b: o MESMO público da 10a (gente do circo e gente de longe, quadro 1 = acenam), agora sem a lona: a borda de cima e da direita de cada um pega a luz quente da Lua Torta (pontilhado). Tocar [0,1] como o público. Recortado onde o ringue fica na frente."})
	var cf := []
	for f in 2:
		var fl: Image = FRONT[f].duplicate()
		clear_rect(fl, Rect2i(43, 0, 42, 18))
		blit(fl, dog_awake(f), 44, 0)
		cf.append(lua_rim(fl, 0, FRONT_Y))
	check_front(cf[0], "f2_crowd_front q0")
	check_front(cf[1], "f2_crowd_front q1")
	save_sheet("arena_noite_mundial_f2_crowd_front", "chave_mundial/arena_noite_mundial_f2_crowd_front.png", cf, 2.0,
		{"pos": [0, FRONT_Y], "note": "Fase 10b: a mesma frente da 10a (baús, escadinha, tambor de bicho), mas o CACHORRO DO CIRCO ACORDOU com a lona subindo: sentado no baú olhando a Lua Torta (quadro 0) e uivando para ela (quadro 1). Borda pegando a luz da lua. Laço a 2 qps. Nada no meio (x 138..502); o canto depois de x 552 continua da fileira do coelho."})
	var rs := lua_rim(ROPES, 0, ROPES_Y)
	check_ropes(rs, "f2_ropes_side")
	save_sheet("arena_noite_mundial_f2_ropes_side", "chave_mundial/arena_noite_mundial_f2_ropes_side.png", [rs], 0.0,
		{"pos": [0, ROPES_Y], "note": "Fase 10b: as mesmas cordas creme e postes listrados da 10a, por cima dos lutadores (z 330), com a borda de cima pegando a luz da Lua Torta."})

# ================================================================== 3. AS CARTAS DO COELHO (32x44)
const CW := 32
const CH := 44
const CARD_TYPES := {
	"fast_hands": "art_boxing", "counter_punch": "passive_counter_punch",
	"submission": "art_bjj", "top_control": "passive_top_control",
	"shin": "art_muay_thai", "thai_clinch": "passive_thai_clinch",
}

func card_shape(face: String) -> Image:
	var im: Image = L.blank(CW, CH)
	L.rrect(im, 0, 0, CW, CH, "ink")
	L.rrect(im, 1, 1, CW - 2, CH - 2, face)
	return im

func mini_moon(im: Image, x: int, y: int, c: String, flip := false) -> void:
	var rows := [".##.", "##..", "#...", "##..", ".##."]
	for j in rows.size():
		for i in 4:
			if rows[j][i] == "#":
				P(im, (x + 3 - i) if flip else (x + i), (y + 4 - j) if flip else (y + j), c)

func card_front(tipo: String) -> Image:
	var im := card_shape("cream")
	for y in range(2, CH - 2):
		for x in range(2, CW - 2):
			var h := hsh(x, y, 31)
			if h < 0.06:
				P(im, x, y, "g3")
			elif h > 0.97:
				P(im, x, y, "white")
	# sombra do papel à direita/embaixo e a moldura fina vermelha
	for y in range(2, CH - 2):
		P(im, CW - 2, y, "g3")
	L.R(im, 2, CH - 2, CW - 4, 1, "g3")
	for x in range(3, CW - 3):
		P(im, x, 3, "r1")
		P(im, x, CH - 4, "r1")
	for y in range(3, CH - 3):
		P(im, 3, y, "r1")
		P(im, CW - 4, y, "r1")
	mini_moon(im, 5, 5, "y0")
	mini_moon(im, CW - 9, CH - 10, "y0", true)
	# o desenho do golpe: o ícone da arte que o jogador usa, no meio, com o efeito do jeito
	var ic := load_png(R + SP + "ui/" + CARD_TYPES[tipo] + ".png")
	var ox := 8
	var oy := 14
	match tipo:
		"fast_hands":
			for k in 3:
				L.R(im, 3 + k, 17 + k * 4, 5 - k, 1, "g2")
			ox = 10
		"counter_punch":
			for t in 9:
				var a := PI * (1.1 + t * 0.1)
				P(im, 16 + int(round(cos(a) * 9.0)), 13 + int(round(sin(a) * 5.0)), "r2")
			P(im, 7, 12, "r2")
			P(im, 8, 11, "r2")
		"submission":
			for k in 3:
				L.R(im, 25, 11 + k * 4, 1, 2, "r2")
		"top_control":
			L.R(im, 5, 31, 22, 1, "g2")
		"shin":
			for t in 10:
				var a := PI * (0.95 + t * 0.07)
				P(im, 17 + int(round(cos(a) * 11.0)), 24 + int(round(sin(a) * 11.0)), "y0")
		"thai_clinch":
			pmap(im, 22, 10, [".#.", "###", ".#."], {"#": "y1"})
	blit(im, ic, ox, oy)
	return im

func card_back() -> Image:
	var im := card_shape("b0")
	for y in range(2, CH - 2):
		for x in range(2, CW - 2):
			if posmod(x + y, 6) == 0 or posmod(x - y, 6) == 0:
				P(im, x, y, "b1")
	for x in range(3, CW - 3):
		P(im, x, 3, "y0")
		P(im, x, CH - 4, "y0")
	for y in range(3, CH - 3):
		P(im, 3, y, "y0")
		P(im, CW - 4, y, "y0")
	# no meio: a Lua Torta com a cartola por cima, num medalhão escuro
	L.ellipse(im, 15.5, 22.5, 10.0, 12.0, "ink")
	L.ellipse(im, 15.5, 22.5, 9.0, 11.0, "d1")
	for y in range(13, 34):
		for x in range(7, 25):
			var d0 := Vector2(x + 0.5, y + 0.5).distance_to(Vector2(15.5, 25.0))
			var d1 := Vector2(x + 0.5, y + 0.5).distance_to(Vector2(19.5, 21.5))
			if d0 <= 7.5 and d1 > 6.0:
				P(im, x, y, "y2" if x + y < 36 else ("y1" if d1 > 7.2 else "y0"))
	L.R(im, 12, 11, 8, 2, "ink")
	L.R(im, 13, 8, 6, 4, "ink")
	L.R(im, 13, 10, 6, 1, "p1")
	L.R(im, 10, 12, 12, 1, "ink")
	return im

func card_riscado() -> Image:
	## o risco do plano B ("ESSA EU NÃO VI"): 2 traços grossos de caneta vermelha por cima da carta do jeito do plano B
	var im: Image = L.blank(CW, CH)
	for s in [[V(5, 8), V(27, 37)], [V(27, 9), V(5, 36)]]:
		var a: Vector2 = s[0]
		var b: Vector2 = s[1]
		var n := int(a.distance_to(b))
		for i in n + 1:
			var p := a.lerp(b, float(i) / n) + V(0, sin(i * 0.7) * 0.6)
			L.R(im, int(p.x) - 1, int(p.y) - 1, 3, 2, "r2")
	var o := ol(im, "r0")
	for i in 12:
		P(o, 8 + i * 2, 40 - (i % 2), "r2")
	return o

func make_cards() -> void:
	save_sheet("world_card_back", "chave_mundial/cards/world_card_back.png", [card_back()], 0.0,
		{"note": "Fase 10b: VERSO da carta do coelho (32x44): azul-noite com o losango, moldura dourada e a Lua Torta com a cartola num medalhão. Virar a carta = escalar x 1 -> 0 (verso) -> 0 -> 1 (frente) em posição inteira, ~0,2 s. Mostrar a 2x ou 3x (inteiro)."})
	for t in CARD_TYPES:
		save_sheet("world_card_" + t, "chave_mundial/cards/world_card_%s.png" % t, [card_front(t)], 0.0,
			{"type": t, "note": "Fase 10b: CARTA DO GOLPE (32x44) do jeito %s: a carta que o coelho tira da cartola na entrada da fase 2 (moment.card_s) e ergue com o JÁ VI! (signal.first_hit_card / card_every). Papel creme com moldura vermelha, meia-lua nos cantos e, no meio, o ícone da arte que o jogador usa (ui/%s) com o efeito do jeito. Mostrar a 2x ou 3x (inteiro)." % [t, CARD_TYPES[t]]})
	save_sheet("world_card_riscado", "chave_mundial/cards/world_card_riscado.png", [card_riscado()], 0.0,
		{"note": "Fase 10b: o RISCO DO PLANO B (32x44, fundo transparente): desenhar POR CIMA da world_card_<jeito do plano B> quando o jogador escolheu plano B para a fase 2: o coelho vira a carta e ela mostra o golpe riscado, com ESSA EU NÃO VI [ROT world_ja_vi_plan_b]."})

# ================================================================== 4. TROFÉU cartola_lua (44x30, pivô 22,29)
func trophy(rare: bool) -> Image:
	var im: Image = L.blank(44, 30)
	# pedestal de madeira com a plaquinha de latão
	L.R(im, 3, 23, 38, 7, "ink")
	L.R(im, 4, 24, 36, 1, "br3")
	L.R(im, 4, 25, 36, 2, "br2")
	L.R(im, 4, 27, 36, 2, "br1")
	L.R(im, 17, 26, 10, 2, "y1" if rare else "y0")
	P(im, 17, 26, "y2" if rare else "y1")
	var top: Image = L.blank(44, 30)
	# a cartola AMASSADA, caída um pouco para a esquerda, com o amassado no meio
	for y in range(5, 21):
		var t := float(21 - y)
		var xl := int(round(11.0 + t * 0.30))
		var xr := int(round(25.0 + t * 0.05))
		if y >= 10 and y <= 13:
			xr -= 2 if (y == 11 or y == 12) else 1   # o amassado
		if y <= 6:
			xl += 6 - y
		for x in range(xl, xr + 1):
			var c := "d1"
			if x <= xl + 1:
				c = "d2"
			elif x >= xr - 1:
				c = "ink"
			if y >= 16 and y <= 18:
				c = "p2" if x <= xl + 1 else "p1"
			P(top, x, y, c)
	P(top, 20, 17, "y1")
	L.ellipse(top, 17.5, 21.5, 11.5, 2.2, "d1")
	L.R(top, 7, 21, 22, 1, "d2")
	# a meia-lua de latão encostada na cartola, de pé no pedestal
	var mc := V(32.5, 14.5)
	for y in range(5, 24):
		for x in range(24, 42):
			var d0 := Vector2(x + 0.5, y + 0.5).distance_to(mc)
			var d1 := Vector2(x + 0.5, y + 0.5).distance_to(mc + V(4.5, -3.5))
			if d0 <= 8.5 and d1 > 6.8:
				var lit := (x + y) < 44
				var c := ("y1" if lit else "y0") if rare else ("y0" if lit else "br3")
				if rare and d1 > 8.0 and lit:
					c = "y2"
				P(top, x, y, c)
	var o := ol(top)
	blit(im, o, 0, 0)
	if rare:
		# a lua ACESA: halo pontilhado em volta e brilhinhos
		for y in range(1, 24):
			for x in range(20, 44):
				var d := Vector2(x + 0.5, y + 0.5).distance_to(mc)
				if d > 9.5 and d < 13.0 and im.get_pixel(x, y).a == 0.0 and bayer(x, y) < 0.3 * (13.0 - d) / 3.5:
					P(im, x, y, "y0")
		for q in [[6, 4], [40, 3], [3, 15]]:
			pmap(im, q[0] - 1, q[1] - 1, [".#.", "#W#", ".#."], {"#": "y1", "W": "y2"})
	else:
		P(im, 30, 9, "y0")
	return im

func make_trophies() -> void:
	save_sheet("trophy_world_cartola", "chave_mundial/trophy_world_cartola.png", [trophy(false)], 0.0,
		{"pivot": [22, 29], "note": "Fase 10b: troféu cartola_lua (lugar 2 da prateleira): a CARTOLA AMASSADA do Cornélio, caída de lado, com a MEIA-LUA DE LATÃO encostada (a Lua Torta já apagada), num pedestal de madeira com plaquinha. 44x30, pivô (22,29) = meio da base, como os outros troféus (no nicho 64x38 fica em (10,7))."})
	save_sheet("trophy_world_cartola_rare", "chave_mundial/trophy_world_cartola_rare.png", [trophy(true)], 0.0,
		{"pivot": [22, 29], "note": "Fase 10b: troféu RARO (desafio cumprido): a mesma cartola, com a LUA ACESA (amarelo vivo, halo pontilhado e brilhinhos) e a plaquinha dourada. 44x30, pivô (22,29)."})


const PW := 176
const PH := 232
var _seed := 1

func pg_paper(seed_: int, fold: String) -> Image:
	var im: Image = L.blank(PW, PH)
	for y in PH:
		for x in PW:
			var c := "cream"
			var h := hsh(x, y, seed_)
			if h < 0.05:
				c = "g3"
			elif h > 0.985:
				c = "white"
			var edge := mini(mini(x, PW - 1 - x), mini(y, PH - 1 - y))
			if edge < 3 and bayer(x, y) < 0.5 - edge * 0.15:
				c = "g3"
			if edge == 0 and hsh(x, y, seed_ + 1) < 0.35:
				continue
			P(im, x, y, c)
	# canto dobrado: o triângulo do canto some e volta dobrado para dentro (verso g3 com o vinco)
	var s := 16
	var right := fold == "tr"
	var top := fold == "tr"
	for j in s:
		for i in s - j:
			var x := (PW - 1 - i) if right else i
			var y := j if top else (PH - 1 - j)
			im.set_pixel(x, y, Color(0, 0, 0, 0))
	for j in s:
		for i in s - j:
			# espelho do triângulo pela diagonal do vinco
			var xi := s - 1 - j
			var yj := s - 1 - i
			var x2 := (PW - 1 - xi) if right else xi
			var y2 := yj if top else (PH - 1 - yj)
			var x1 := (PW - 1 - i) if right else i
			var y1 := j if top else (PH - 1 - j)
			if i + j >= s - 1:
				continue
			P(im, x2, y2, "g3" if hsh(i, j, 4) > 0.15 else "g2")
	for k in s:
		var xk := (PW - 1 - (s - 1 - k)) if right else (s - 1 - k)
		var yk := k if top else (PH - 1 - k)
		P(im, xk, yk, "g2")
	return im

func coffee(im: Image, cx: int, cy: int, r: float) -> void:
	for y in range(int(cy - r - 2), int(cy + r + 3)):
		for x in range(int(cx - r - 2), int(cx + r + 3)):
			var d := Vector2(x - cx, y - cy).length()
			if absf(d - r) < 1.1 and hsh(x, y, 41) < 0.75:
				shd(im, x, y, -1)
			elif d < r - 1.0 and bayer(x, y) < 0.12:
				shd(im, x, y, -1)

func crease(im: Image, y0: int) -> void:
	for x in PW:
		var y := y0 + int(round(sin(x * 0.05) * 1.2))
		if im.get_pixel(x, y).a > 0.0 and im.get_pixel(x, y) != L.C.b1:
			P(im, x, y, "g3")
			if im.get_pixel(x, y + 1).a > 0.0 and im.get_pixel(x, y + 1) != L.C.b1:
				P(im, x, y + 1, "white")

## Linha de caneta com tremido (traço de gente comum)
func pen(im: Image, a: Vector2, b: Vector2, c := "b1", wob := 0.7) -> void:
	_seed += 1
	var n := int(maxf(absf(b.x - a.x), absf(b.y - a.y))) + 1
	var nrm := (b - a).orthogonal().normalized() if (b - a).length() > 0.0 else Vector2.ZERO
	var prev := Vector2i(-999, -999)
	for i in n + 1:
		var t := float(i) / float(maxi(n, 1))
		var j := sin(t * 7.0 + _seed * 1.7) * wob + sin(t * 17.0 + _seed) * wob * 0.4
		var p := a.lerp(b, t) + nrm * j
		var q := Vector2i(int(round(p.x)), int(round(p.y)))
		if prev.x > -999 and (absi(q.x - prev.x) > 1 or absi(q.y - prev.y) > 1):
			L.line(im, prev.x, prev.y, q.x, q.y, c)
		P(im, q.x, q.y, c)
		prev = q

func pen_poly(im: Image, pts: Array, c := "b1", closed := false, wob := 0.7) -> void:
	for i in pts.size() - 1:
		pen(im, pts[i], pts[i + 1], c, wob)
	if closed:
		pen(im, pts[pts.size() - 1], pts[0], c, wob)

func pen_oval(im: Image, cx: float, cy: float, rx: float, ry: float, c := "b1", wob := 0.4, a0 := 0.0, a1 := TAU) -> void:
	var pts := []
	var n := int(maxf(rx, ry) * 1.2) + 8
	for i in n + 1:
		var a := lerpf(a0, a1, float(i) / n)
		pts.append(Vector2(cx + cos(a) * rx, cy + sin(a) * ry))
	pen_poly(im, pts, c, false, wob)

func hatch(im: Image, r: Rect2i, inside: Callable, c := "b2", step := 3, dir := 1) -> void:
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			if posmod(x * dir + y, step) == 0 and inside.call(x, y):
				P(im, x, y, c)

## canetinha (versão rara): pinta a área em listras de traço, deslocada (fora da linha)
func marker(im: Image, r: Rect2i, inside: Callable, c: String, off := Vector2i(1, 1)) -> void:
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			if inside.call(x - off.x, y - off.y) and (y % 4 != 0 or bayer(x, y) < 0.5):
				P(im, x, y, c)

func ell_in(cx: float, cy: float, rx: float, ry: float) -> Callable:
	return func(x: int, y: int) -> bool: return Vector2((x - cx) / rx, (y - cy) / ry).length() <= 1.0

func rect_in(rr: Rect2i) -> Callable:
	return func(x: int, y: int) -> bool: return rr.has_point(Vector2i(x, y))

func hand_text(im: Image, s: String, xc: int, y: int, c := "b1") -> void:
	var w: int = L.text_w(s, 1)
	var x := xc - w / 2
	for i in s.length():
		var ch := s[i]
		var dy := int(round(sin(i * 1.9 + _seed) * 0.8))
		L.text(im, ch, x, y + dy, c, 1)
		x += L.glyph_w(ch) + 1

func panel_box(im: Image, r: Rect2i) -> void:
	pen_poly(im, [Vector2(r.position), Vector2(r.end.x, r.position.y), Vector2(r.end), Vector2(r.position.x, r.end.y)], "b1", true, 0.6)

func esconderijo_stamp(im: Image, cx: int, cy: int) -> void:
	for y in range(cy - 9, cy + 10):
		for x in range(cx - 9, cx + 10):
			var d := Vector2(x - cx, y - cy).length()
			if (absf(d - 8.0) < 0.8 or absf(d - 6.0) < 0.5) and hsh(x, y, 61) < 0.8:
				P(im, x, y, "r1")
	cat_stamp(im, cx - 2, cy - 2, "r1")

func gold_seal(im: Image, cx: int, cy: int) -> void:
	for q in [[-4, 8, -7, 17], [4, 8, 7, 17]]:
		for k in 3:
			L.line(im, cx + q[0] + k - 1, cy + q[1], cx + q[2] + k - 1, cy + q[3], "r1" if k else "r0")
	for y in range(cy - 13, cy + 14):
		for x in range(cx - 13, cx + 14):
			var v := Vector2(x - cx, y - cy)
			var d := v.length()
			var rr := 10.5 + 1.2 * sin(v.angle() * 12.0)
			if d <= rr + 1.0:
				P(im, x, y, "ink" if d > rr else ("y0" if d > 7.5 else ("y1" if v.x + v.y < 0 else "y0")))
	L.ring(im, cx + 0.5, cy + 0.5, 7.5, 7.5, 1.0, "br2")
	cat_stamp(im, cx - 2, cy - 2, "ink")
	P(im, cx - 3, cy - 5, "y2")
	P(im, cx - 4, cy - 4, "y2")

func signature(im: Image, x: int, y: int) -> void:
	pen_poly(im, [Vector2(x, y + 3), Vector2(x + 4, y), Vector2(x + 6, y + 4), Vector2(x + 10, y + 1), Vector2(x + 13, y + 4),
		Vector2(x + 18, y), Vector2(x + 20, y + 3), Vector2(x + 30, y + 2)], "b1", false, 0.3)
# ================================================================== 5. PÁGINA 3 DO ÁLBUM (176x232)
const P1 := Rect2i(8, 24, 78, 76)
const P2 := Rect2i(90, 24, 78, 76)
const P3 := Rect2i(8, 104, 160, 102)

## "A NOITE EM QUE A LUA ERA DE PAPEL" (o vendedor de espetinho, o mesmo da página do Magno)
func page_w3(rare: bool) -> Image:
	_seed = 500
	var im := pg_paper(117, "tr")
	coffee(im, 30, 214, 10.0)
	hand_text(im, "A NOITE EM QUE A LUA", 84, 3)
	hand_text(im, "ERA DE PAPEL", 84, 12)
	# --- quadro 1: a lona do circo indo embora pelo céu, as cordas penduradas, os mastros ficando
	if rare:
		marker(im, P1, func(x, y): return y > 30 and y < 62 and absf(x - 47) < (y - 30) * 0.8 and posmod(x / 4, 2) == 0, "r2")
		marker(im, P1, rect_in(Rect2i(12, 26, 72, 10)), "b1", Vector2i.ZERO)
	pen_poly(im, [Vector2(47, 30), Vector2(22, 60), Vector2(72, 60)], "b1", true, 0.5)
	for k in 5:
		pen(im, Vector2(47, 31), Vector2(27 + k * 10, 59), "b2", 0.3)
	for x in range(24, 72, 6):
		pen_oval(im, x + 3, 60, 3, 2, "b1", 0.1, 0.0, PI)
	for k in 3:
		pen(im, Vector2(30 + k * 16, 62), Vector2(28 + k * 16 + (k - 1) * 2, 74), "b2", 0.6)
	pen(im, Vector2(30, 96), Vector2(30, 70), "b1", 0.2)
	pen(im, Vector2(64, 96), Vector2(64, 70), "b1", 0.2)
	pen(im, Vector2(30, 72), Vector2(64, 72), "b1", 0.2)
	for k in 3:
		pen(im, Vector2(12, 40 + k * 6), Vector2(20, 38 + k * 6), "b2", 0.3)
		pen(im, Vector2(74, 38 + k * 6), Vector2(82, 36 + k * 6), "b2", 0.3)
	hand_text(im, "FLAP!", 70, 84)
	pen(im, Vector2(12, 96), Vector2(82, 96), "b2", 0.8)
	panel_box(im, P1)
	# --- quadro 2: a lua de papel no cacho de balões, com remendo, e a pergunta
	if rare:
		marker(im, P2, func(x, y): return ell_in(126, 64, 20, 20).call(x, y) and not ell_in(134, 57, 16, 16).call(x, y), "y1")
		marker(im, P2, ell_in(118, 33, 5, 5), "r2", Vector2i.ZERO)
		marker(im, P2, ell_in(130, 31, 5, 5), "b2", Vector2i.ZERO)
		marker(im, P2, ell_in(141, 34, 5, 5), "y0", Vector2i.ZERO)
	pen_oval(im, 126, 64, 20, 20, "b1", 0.5, 0.75, 5.6)
	pen_oval(im, 134, 57, 16, 16, "b1", 0.4, 1.25, 4.1)
	pen_poly(im, [Vector2(113, 66), Vector2(119, 66), Vector2(119, 72), Vector2(113, 72)], "b1", true, 0.2)
	pen(im, Vector2(113, 66), Vector2(119, 72), "b2", 0.1)
	pen(im, Vector2(119, 66), Vector2(113, 72), "b2", 0.1)
	for b in [[118, 33], [130, 31], [141, 34]]:
		pen_oval(im, b[0], b[1], 5, 5, "b1", 0.3)
		pen(im, Vector2(b[0], b[1] + 5), Vector2(124, 46), "b2", 0.2)
	hand_text(im, "PAPEL?!", 148, 86)
	pen(im, Vector2(150, 80), Vector2(140, 70), "b1", 0.3)
	pen(im, Vector2(140, 70), Vector2(144, 70), "b1", 0.1)
	pen(im, Vector2(140, 70), Vector2(140, 74), "b1", 0.1)
	panel_box(im, P2)
	# --- quadro 3: a cartola enorme com o VULTO LÁ DENTRO (o erro: ele desenhou o vulto dentro da cartola), o coelho
	# fazendo a reverência, a lua de verdade de volta no céu e a barraquinha de espetinho dele no canto
	if rare:
		marker(im, P3, rect_in(Rect2i(33, 132, 62, 62)), "d2")
		marker(im, P3, rect_in(Rect2i(33, 178, 62, 6)), "p1", Vector2i.ZERO)
		marker(im, P3, ell_in(64, 158, 13, 16), "cream", Vector2i.ZERO)
		marker(im, Rect2i(56, 146, 18, 5), func(x, y): return y >= 147 and y <= 149 and x > 56 and x < 72, "r2", Vector2i.ZERO)
		marker(im, P3, ell_in(148, 126, 8, 8), "y1", Vector2i.ZERO)
		marker(im, P3, func(x, y): return ell_in(124, 170, 11, 16).call(x, y) or ell_in(120, 144, 8, 7).call(x, y), "g2")
	pen_poly(im, [Vector2(32, 194), Vector2(32, 132), Vector2(96, 132), Vector2(96, 194)], "b1", false, 0.4)
	pen(im, Vector2(20, 194), Vector2(108, 194), "b1", 0.3)
	pen_oval(im, 64, 195, 44, 4, "b1", 0.3, 0.0, PI)
	pen(im, Vector2(32, 178), Vector2(96, 178), "b1", 0.3)
	pen(im, Vector2(32, 184), Vector2(96, 184), "b1", 0.3)
	hatch(im, Rect2i(33, 133, 62, 45), func(x, y): return not ell_in(64, 157, 17, 20).call(x, y), "b2", 3, -1)
	# a janela de raio-x: tracejado em volta do vulto
	for i in 40:
		if i % 2 == 0:
			var a := TAU * i / 40.0
			var b := TAU * (i + 1) / 40.0
			pen(im, Vector2(64 + cos(a) * 17, 157 + sin(a) * 20), Vector2(64 + cos(b) * 17, 157 + sin(b) * 20), "b1", 0.0)
	# o vulto lá dentro: capuz de orelhas de gato, a faixa dos olhos, o punho erguido
	pen_oval(im, 64, 150, 6, 6, "b1", 0.2)
	pen(im, Vector2(59, 145), Vector2(58, 140), "b1", 0.1)
	pen(im, Vector2(58, 140), Vector2(61, 144), "b1", 0.1)
	pen(im, Vector2(69, 145), Vector2(70, 140), "b1", 0.1)
	pen(im, Vector2(70, 140), Vector2(67, 144), "b1", 0.1)
	pen(im, Vector2(58, 149), Vector2(70, 149), "b1", 0.1)
	pen(im, Vector2(64, 156), Vector2(64, 168), "b1", 0.2)
	pen(im, Vector2(64, 160), Vector2(73, 152), "b1", 0.2)
	pen_oval(im, 74, 150, 2, 2, "b1", 0.1)
	pen(im, Vector2(64, 160), Vector2(55, 165), "b1", 0.2)
	pen(im, Vector2(64, 168), Vector2(59, 174), "b1", 0.2)
	pen(im, Vector2(64, 168), Vector2(69, 174), "b1", 0.2)
	hand_text(im, "AQUI DENTRO!", 64, 112)
	pen(im, Vector2(64, 120), Vector2(64, 130), "b1", 0.3)
	pen(im, Vector2(64, 130), Vector2(61, 127), "b1", 0.1)
	pen(im, Vector2(64, 130), Vector2(67, 127), "b1", 0.1)
	# o coelho fazendo a reverência (orelha caída, a mão na aba da cartola)
	pen_oval(im, 124, 170, 11, 16, "b1", 0.4)
	pen_oval(im, 120, 144, 8, 7, "b1", 0.3)
	pen_poly(im, [Vector2(116, 138), Vector2(110, 120), Vector2(114, 118), Vector2(121, 137)], "b1", false, 0.3)
	pen_poly(im, [Vector2(124, 139), Vector2(134, 130), Vector2(140, 136), Vector2(127, 142)], "b1", false, 0.3)
	P(im, 116, 143, "b1")
	pen(im, Vector2(115, 166), Vector2(100, 186), "b1", 0.3)
	pen_oval(im, 99, 188, 3, 3, "b1", 0.1)
	pen(im, Vector2(118, 186), Vector2(114, 202), "b1", 0.3)
	pen(im, Vector2(130, 186), Vector2(134, 202), "b1", 0.3)
	pen(im, Vector2(110, 202), Vector2(118, 202), "b1", 0.1)
	pen(im, Vector2(132, 202), Vector2(140, 202), "b1", 0.1)
	pen_oval(im, 136, 176, 3, 3, "b2", 0.2)
	# a lua de verdade de volta, com os risquinhos de brilho, e as estrelas
	pen_oval(im, 148, 126, 8, 8, "b1", 0.3)
	for k in 8:
		var a := TAU * k / 8.0
		pen(im, Vector2(148 + cos(a) * 11, 126 + sin(a) * 11), Vector2(148 + cos(a) * 14, 126 + sin(a) * 14), "b2", 0.1)
	hand_text(im, "VOLTOU!", 146, 106, "b2")
	for s in [[20, 116], [100, 112], [160, 160], [24, 138]]:
		pen(im, Vector2(s[0] - 1, s[1]), Vector2(s[0] + 1, s[1]), "b2", 0.0)
		pen(im, Vector2(s[0], s[1] - 1), Vector2(s[0], s[1] + 1), "b2", 0.0)
	# a barraquinha de espetinho do desenhista (ele sempre se desenha), com fumaça
	pen_poly(im, [Vector2(144, 204), Vector2(144, 192), Vector2(166, 192), Vector2(166, 204)], "b1", false, 0.3)
	for k in 3:
		pen(im, Vector2(147 + k * 7, 190), Vector2(150 + k * 7, 182), "b1", 0.2)
	pen_oval(im, 156, 175, 3, 2, "b2", 0.3, PI, TAU)
	if rare:
		marker(im, P3, rect_in(Rect2i(145, 193, 21, 11)), "r2", Vector2i(1, 0))
		for q in [[20, 116], [100, 112], [160, 160], [24, 138]]:
			P(im, q[0], q[1], "y1")
	pen(im, Vector2(12, 203), Vector2(142, 203), "b2", 0.8)
	panel_box(im, P3)
	esconderijo_stamp(im, 158, 219)
	signature(im, 60, 214)
	if rare:
		gold_seal(im, 154, 40)
	return im

func make_comics() -> void:
	var common := "176x232. Desenhar a 1x (ou 2x inteiro) no álbum; título, desenhista e legenda completos [ROT comic_w3_title/_artist/_caption] a UI escreve fora da página (na página só o título à mão, o rabisco de assinatura e o carimbo do Esconderijo)."
	save_sheet("comic_w3", "chave_mundial/comic/comic_w3.png", [page_w3(false)], 0.0,
		{"note": "Fase 10b: página 3 do álbum, do CORNÉLIO, 'A NOITE EM QUE A LUA ERA DE PAPEL' (o vendedor de espetinho, o mesmo da página do Magno). 1) a lona do circo indo embora pelo céu, as cordas penduradas, os mastros ficando, FLAP!; 2) a lua de papel no cacho de balões, com o remendo, PAPEL?!; 3) a cartola enorme com o VULTO LÁ DENTRO num tracejado de raio-x (o erro: ele desenhou o vulto dentro da cartola), AQUI DENTRO!, o coelho fazendo a reverência, a lua de verdade de volta (VOLTOU!) e a barraquinha de espetinho dele no canto. Canto de cima dobrado, mancha de café. " + common})
	save_sheet("comic_w3_rare", "chave_mundial/comic/comic_w3_rare.png", [page_w3(true)], 0.0,
		{"note": "Fase 10b: VERSÃO RARA do Cornélio (desafio cumprido): canetinha fora da linha (gomos vermelhos da lona, céu azul, lua amarela, balões coloridos, cartola com a fita roxa, o vulto com a faixa vermelha, coelho cinza, a lua de verdade amarela, barraquinha vermelha), estrelas amarelas e o SELO DOURADO DO GATO. " + common})

# ================================================================== 6. MARCO DO MENU: a Lua Torta na parede de cartazes
const MENU_POS := Vector2i(422, 178)
const MENU_SIZE := Vector2i(60, 92)
const BAND_Y1 := 112

func luz_menu(x: int, y: int) -> int:
	## a mesma luz do menu do gerador da 8b4 (o facho do meio e o vinhete dos cantos)
	var n := 1
	if y >= BAND_Y1:
		var t := clampf(float(y - BAND_Y1) / float(360 - BAND_Y1), 0.0, 1.0)
		var hw := lerpf(74.0, 196.0, t)
		var d := absf(x - 320.0) / hw
		if d < 0.82 or (d < 1.0 and bayer(x, y) * 16.0 >= 8.0):
			n = 0
	var dx := absf(x - 320.0) / 320.0
	var dy := float(y) / 360.0
	var e := dx * dx * 0.9 + dy * dy * 0.3
	if e > 0.78 or (e > 0.66 and bayer(x, y) * 16.0 < 8.0):
		n += 1
	return mini(n, 2)

func menu_lua() -> Image:
	var w := MENU_SIZE.x
	var h := MENU_SIZE.y
	var obj: Image = L.blank(w, h)
	var c := V(29, 40)
	# o crescente de papel e arame, torto, ACESO (é o marco: a lua que o vulto apagou e guardou)
	for y in range(16, 64):
		for x in range(6, 54):
			var d0 := Vector2(x + 0.5, y + 0.5).distance_to(c)
			var d1 := Vector2(x + 0.5, y + 0.5).distance_to(c + V(9, -7))
			if d0 <= 21.0 and d1 > 17.0:
				var lv := 1.4 + (d1 - 17.0) / 10.0 - (x + y - 60) * 0.02
				var col := rampc(["y0", "y1", "y2"], lv, x, y)
				var u := atan2(y - c.y, x - c.x)
				if absf(fmod(u + TAU, 0.45) - 0.225) < 0.03 or posmod(int(d0), 6) == 0:
					col = "br3" if lv > 1.6 else "br2"
				P(obj, x, y, col)
	L.R(obj, 13, 45, 6, 5, "y2")       # o remendo
	L.R(obj, 13, 45, 6, 1, "br3")
	L.R(obj, 13, 45, 1, 5, "br3")
	# o ingresso do circo pendurado na ponta de baixo, com o canhoto picotado
	var tk := Rect2i(8, 70, 44, 15)
	L.R(obj, tk.position.x, tk.position.y, tk.size.x, tk.size.y, "cream")
	L.R(obj, tk.position.x, tk.position.y, tk.size.x, 1, "white")
	L.R(obj, tk.position.x + 1, tk.position.y + 2, tk.size.x - 2, 1, "r1")
	L.R(obj, tk.position.x + 1, tk.end.y - 3, tk.size.x - 2, 1, "r1")
	for y in range(tk.position.y + 1, tk.end.y - 1, 2):
		P(obj, tk.position.x + 11, y, "g2")
	mini_moon(obj, tk.position.x + 3, tk.position.y + 5, "r1")
	L.text_center(obj, "CIRCO", tk.position.x + 28, tk.position.y + 4, "r1")
	var ob := ol(obj)
	var im: Image = L.blank(w, h)
	# o halo quente da lanterna na parede (pontilhado esparso, só na área livre em volta)
	var wall := load_png(OUT + "menu/menu_parede.png")
	for y in h:
		for x in w:
			var d := Vector2(x + 0.5, y + 0.5).distance_to(c + V(-2, 2))
			if d < 29.0 and d > 14.0 and bayer(x, y) < 0.42 * (29.0 - d) / 15.0:
				im.set_pixel(x, y, L.shade(wall.get_pixel(MENU_POS.x + x, MENU_POS.y + y), 1))
	# prego e o barbante em V
	pmap(im, 28, 0, [".#.", "#G#", ".#."], {"#": "ink", "G": "g2"})
	for p in [[V(29, 2), V(17, 22)], [V(29, 2), V(40, 20)]]:
		curve(im, [p[0], p[1]], "g3")
	curve(ob, [V(26, 61), V(26, 70)], "g3")
	blit(im, ob, 0, 0)
	cat_stamp(im, 46, 80, "r2")
	# a luz do menu já pintada na posição (só no objeto; o halo já é parede clareada)
	for y in h:
		for x in w:
			if ob.get_pixel(x, y).a > 0.0:
				im.set_pixel(x, y, L.shade(im.get_pixel(x, y), -mini(1, luz_menu(MENU_POS.x + x, MENU_POS.y + y))))
	return im

var MENU_WALL: Image

func make_menu() -> void:
	var it := menu_lua()
	save_sheet("menu_item_lua_torta", "menu/menu_item_lua_torta.png", [it], 0.0,
		{"pos": [MENU_POS.x, MENU_POS.y], "parede_id": "lua_torta", "requires": {"black_cat_world_won": true},
		"note": "Fase 10b: marco do menu (camada lua_torta da assets/sprites/menu/parede.json, já registrada): a LUA TORTA de papel e arame ACESA, pendurada num prego por um barbante em V, com o ingresso do CIRCO no canhoto e o carimbo do gato; o halo quente é a própria parede clareada (pontilhado). 60x92 em (422,178): à direita da coluna dos botões, embaixo da foto antiga, em cima do cartaz do Apagão, 2 px de folga de tudo."})
	# confere a folga na parede (como a 8b4)
	var wall := load_png(OUT + "menu/menu_parede.png")
	var pj: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(OUT + "menu/parede.json"))
	var pr := Rect2i(MENU_POS, it.get_size())
	var bad := 0
	for lay in pj.layers:
		if str(lay.id) == "lua_torta":
			continue
		var li := load_png(R + str(lay.file).replace("res://", ""))
		wall.blend_rect(li, Rect2i(Vector2i.ZERO, li.get_size()), Vector2i(int(lay.pos[0]), int(lay.pos[1])))
		if Rect2i(int(lay.pos[0]), int(lay.pos[1]), li.get_width(), li.get_height()).grow(2).intersects(pr):
			bad += 1
			CHECKS.append("menu: a Lua Torta encosta em " + str(lay.id))
	if Rect2i(226, 156, 188, 128).grow(2).intersects(pr) or pr.end.y > 348:
		bad += 1
		CHECKS.append("menu: a Lua Torta fora da área livre")
	CHECKS.append("menu: lua_torta %s em %s; %d problemas (coluna dos botões, piso y 348, 2 px de folga)" % [pr.size, pr.position, bad])
	wall.blend_rect(it, Rect2i(Vector2i.ZERO, it.get_size()), MENU_POS)
	MENU_WALL = wall

# ================================================================== 7. ESTILO world_lua_torta (camiseta)
func make_style_icon() -> void:
	var im: Image = L.blank(16, 16)
	pmap(im, 1, 2, [
		"..bb......bb..",
		".bBBb....bBBb.",
		"bBBBBbkkbBBBBb",
		"bBBBBBBBBBBBBb",
		".bbBBBBBBBBbb.",
		"...BBBBBBBBb..",
		"...BBBBBBBBb..",
		"...BBBBBBBBb..",
		"...BBBBBBBBb..",
		"...BBBBBBBBb..",
		"...bbbbbbbbb..",
	], {"b": "b0", "B": "b1", "k": "d1"})
	# a lua torta amarela no peito
	pmap(im, 6, 6, [".YY.", "Yy..", "Y...", "Yy..", ".YY."], {"Y": "y1", "y": "y0"})
	var o := ol(im)
	cat_stamp(o, 0, 11, "y1")
	save_sheet("icon_style_world_lua_torta", "ui/icon_style_world_lua_torta.png", [o], 0.0,
		{"note": "Fase 10b: estilo CAMISETA LUA TORTA (world_lua_torta, top_color): camiseta azul-noite com a lua torta amarela no peito, com o carimbo do gato (como os outros estilos da noite). A opção em disciples.json já troca a camiseta por b0/b1/y1 (o claro vira amarelo). A lua estampada NO LUTADOR seria uma camada nova do Artista de Personagens (não existe: hoje é só a troca de cor)."})

# ================================================================== 8. PASSIVA adv_ja_vi (JÁ VI ISSO)
func icon_ja_vi(sz: int) -> Image:
	## a carta do coelho (creme, moldura vermelha) com o OLHO aberto no meio: ele já viu o seu golpe
	var im: Image = L.blank(sz, sz)
	if sz >= 16:
		pmap(im, 0, 0, [
			"...##########...",
			"...#cccccccc#...",
			"...#crrrrrrc#...",
			"...#cr....rc#...",
			"...#cr.kk.rc#...",
			"...#ckwwwwkc#...",
			"...#kwwbbwwk#...",
			"...#kwbiibwk#...",
			"...#kwbiibwk#...",
			"...#kwwbbwwk#...",
			"...#ckwwwwkc#...",
			"...#cr.kk.rc#...",
			"...#cr....rc#...",
			"...#crrrrrrc#...",
			"...#ggggggggg#..",
			"...###########..",
		], {"#": "ink", "c": "cream", "r": "r1", "k": "ink", "w": "white", "b": "b2", "i": "ink", ".": "cream", "g": "g3"})
		# os 3 risquinhos de "já vi" no canto (o mesmo gesto da carta erguida)
		for q in [[14, 1], [15, 3], [14, 5]]:
			P(im, q[0], q[1], "y1")
		P(im, 7, 7, "white")
	else:
		pmap(im, 0, 0, [
			".#######.",
			".#ccccc#.",
			".#ckkkc#.",
			".#kwbwk#.",
			".#kbibk#.",
			".#kwbwk#.",
			".#ckkkc#.",
			".#ggggg#.",
			".#######.",
		], {"#": "ink", "c": "cream", "k": "ink", "w": "white", "b": "b2", "i": "ink", "g": "g3"})
		P(im, 8, 0, "y1")
	return im

func make_passive_icon() -> void:
	save_sheet("adv_ja_vi", "ui/adv_ja_vi.png", [icon_ja_vi(16)], 0.0,
		{"note": "Fase 10b: passiva adv_ja_vi (JÁ VI ISSO) do Cornélio 16x16: a carta do coelho (creme, moldura vermelha) com o OLHO aberto no meio e os risquinhos amarelos no canto. É também o ícone do sinal JÁ VI! [ROT world_ja_vi] na luta, como os outros adv_* (SUMIU!, ATRAVESSOU)."})
	save_sheet("adv_ja_vi_9", "ui/adv_ja_vi_9.png", [icon_ja_vi(9)], 0.0, {"note": "Fase 10b: adv_ja_vi 9x9."})

# ================================================================== PRANCHA
func titulo(im: Image, s: String, x: int, y: int) -> void:
	L.text(im, s, x, y, "y1", 2, "ink")

func sub(im: Image, s: String, x: int, y: int) -> void:
	L.text(im, s, x, y, "y0", 1)

func nota(im: Image, s: String, x: int, y: int) -> void:
	L.text(im, s, x, y, "g3", 1)

func half(src: Image) -> Image:
	var s: Image = src.duplicate()
	s.resize(src.get_width() / 2, src.get_height() / 2, Image.INTERPOLATE_NEAREST)
	return s

func layered(bg: Image, f2: bool, f: int, chars: bool) -> Image:
	var im: Image = bg.duplicate()
	if f2:
		blit(im, F["arena_noite_mundial_f2_luzes"][f], META["arena_noite_mundial_f2_luzes"].pos[0], META["arena_noite_mundial_f2_luzes"].pos[1])
	blit(im, F["arena_noite_mundial_f2_crowd_back"][f] if f2 else CB[f], 0, CROWD_Y)
	if chars:
		feet_shadow(im, 296)
		feet_shadow(im, 346)
		blit(im, PLAYER, 296 - 56, 318 - 98)
		blit(im, rabbit_fighter(false), 346 - 45, 318 - 118)
	blit(im, F["arena_noite_mundial_f2_ropes_side"][0] if f2 else ROPES, 0, ROPES_Y)
	blit(im, F["arena_noite_mundial_f2_crowd_front"][f] if f2 else FRONT[f], 0, FRONT_Y)
	return im

func prancha() -> void:
	var W := 1324
	var im: Image = L.blank(W, 2900)
	im.fill(L.C.d1)
	var X2 := 14 + 640 + 16
	titulo(im, "10B - CORNÉLIO: CENÁRIO E PEÇAS (ARTE FINAL PLACEHOLDER)", 14, 10)
	nota(im, "GERADO POR CÓDIGO (tools/art/make_arte_fase10b.gd), SÓ A PALETA DE 45, SEM ALFA PARCIAL NEM MODULATE. IDS EM tools/art/fase10b_pecas.json (O UI/UX REGISTRA NO MANIFEST).", 14, 32)
	nota(im, "AS CAMADAS DA 10A NÃO MUDARAM. O COELHO LUTADOR AQUI É A SILHUETA DE MARCAÇÃO (O DE VERDADE É DO ARTISTA DE PERSONAGENS).", 14, 42)
	var y := 62
	titulo(im, "1. A VIRADA: A LONA INTEIRA SOBE (arena_noite_mundial_lona_sobe, 7 QUADROS)", 14, y)
	y += 24
	var lf: Array = F["arena_noite_mundial_lona_sobe"]
	for i in 8:
		var src: Image = layered(lf[i], i == 6, 0, false) if i < 7 else layered(F2BG1, true, 0, false)
		var cx := 14 + (i % 4) * 326
		var cy := y + (i / 4) * 204
		sub(im, ("QUADRO %d" % i) if i < 7 else "DEPOIS: A LUA TORTA ACESA (F2_BG)", cx, cy)
		blit(im, half(src), cx, cy + 12)
	y += 2 * 204 + 4
	sub(im, "QUADRO 3 EM 1X (COM O PÚBLICO, AS CORDAS E A FRENTE DA 10A)", 14, y)
	sub(im, "QUADRO 5 EM 1X", X2, y)
	y += 12
	blit(im, layered(lf[3], false, 0, false), 14, y)
	blit(im, layered(lf[5], false, 1, false), X2, y)
	y += 370
	titulo(im, "2. A ARENA DA FASE 2 (arena_noite_mundial_f2_*)", 14, y)
	y += 24
	sub(im, "AS 4 CAMADAS DA FASE 2 MONTADAS, COM O VULTO E A MARCAÇÃO DO COELHO", 14, y)
	sub(im, "EM 2X: A LUA TORTA ACESA, O CABO ATÉ O CAMINHÃO, O MASTRO COM A BORDA QUENTE", X2, y)
	y += 12
	blit(im, layered(F2BG1, true, 0, true), 14, y)
	blit(im, scaled(F2BG1.get_region(Rect2i(320, 46, 320, 180)), 2), X2, y)
	y += 366
	sub(im, "A LUA TORTA (RECORTE f2_lua_torta): 0 APAGADA, 1, 2, 3 ACESA, 4 PISCA", 14, y)
	y += 12
	var lt: Array = F["arena_noite_mundial_f2_lua_torta"]
	var lw: int = lt[0].get_width()
	for i in lt.size():
		blit(im, lt[i], 14 + i * (lw + 6), y)
	var lh: int = lt[0].get_height()
	y += lh + 10
	sub(im, "A LUA DE VERDADE: SOLTA (world_lua_real, 4X) E DE VOLTA AO CÉU (f2_lua_real, 2X: SEM / VOLTOU)", 14, y)
	sub(im, "O CACHORRO DO CIRCO ACORDOU (f2_crowd_front, 4X: OLHA / UIVA)", X2, y)
	y += 12
	var wl: Array = F["world_lua_real"]
	blit(im, scaled(wl[0], 4), 14, y)
	blit(im, scaled(wl[1], 4), 14 + 112, y)
	var lr: Array = F["arena_noite_mundial_f2_lua_real"]
	blit(im, scaled(lr[0], 2), 14 + 230, y)
	blit(im, scaled(lr[1], 2), 14 + 230 + lr[0].get_width() * 2 + 8, y)
	var cf: Array = F["arena_noite_mundial_f2_crowd_front"]
	blit(im, scaled(cf[0].get_region(Rect2i(0, 0, 90, 30)), 4), X2, y)
	blit(im, scaled(cf[1].get_region(Rect2i(0, 0, 60, 30)), 4), X2 + 370, y)
	y += maxi(lr[0].get_height() * 2, 120) + 14
	titulo(im, "3. PEÇAS", 14, y)
	y += 24
	sub(im, "CARTAS DO COELHO (3X): VERSO, OS 6 JEITOS, O RISCO DO PLANO B E UM PLANO B RISCADO (MÃO RÁPIDA)", 14, y)
	y += 12
	var ids := ["world_card_back"]
	for t in CARD_TYPES:
		ids.append("world_card_" + t)
	ids.append("world_card_riscado")
	for i in ids.size():
		var bgc: Image = L.blank(CW, CH)
		if ids[i] == "world_card_riscado":
			bgc.fill(L.C.g0)
		blit(bgc, F[ids[i]][0], 0, 0)
		blit(im, scaled(bgc, 3), 14 + i * 104, y)
	var pb: Image = (F["world_card_fast_hands"][0] as Image).duplicate()
	blit(pb, F["world_card_riscado"][0], 0, 0)
	blit(im, scaled(pb, 3), 14 + ids.size() * 104 + 10, y)
	y += CH * 3 + 14
	sub(im, "TROFÉU cartola_lua (4X): NORMAL E RARO", 14, y)
	sub(im, "PÁGINA 3 DO ÁLBUM: comic_w3 E comic_w3_rare (1X)", 420, y)
	sub(im, "ESTILO (4X)", 830, y)
	y += 12
	blit(im, scaled(F["trophy_world_cartola"][0], 4), 14, y)
	blit(im, scaled(F["trophy_world_cartola_rare"][0], 4), 14 + 190, y)
	blit(im, F["comic_w3"][0], 420, y)
	blit(im, F["comic_w3_rare"][0], 420 + 186, y)
	blit(im, scaled(F["icon_style_world_lua_torta"][0], 4), 830, y)
	sub(im, "PASSIVA adv_ja_vi (4X): 16 E 9", 830, y + 76)
	blit(im, scaled(F["adv_ja_vi"][0], 4), 830, y + 88)
	blit(im, scaled(F["adv_ja_vi_9"][0], 4), 910, y + 88)
	y += 240
	sub(im, "MARCO DO MENU: A PAREDE COM TODAS AS CAMADAS E A LUA TORTA (lua_torta)", 14, y)
	sub(im, "EM 3X", X2, y)
	y += 12
	blit(im, MENU_WALL, 14, y)
	blit(im, scaled(MENU_WALL.get_region(Rect2i(400, 140, 200, 140)), 3).get_region(Rect2i(0, 0, 640, 360)), X2, y)
	y += 370
	var notes := [
		"LÓGICA: A LONA É PANO E SOBE INTEIRA (TETO, SANEFA, PAREDE, JANELA, CORTINA); O QUE TEM PÉ FICA (MASTROS, TRELIÇA, TRAPÉZIO, ESCADA, HOLOFOTES, A PLACA NAS CORRENTES).",
		"  AS AMARRAS E AS BANDEIROLAS DAS LATERAIS SOBEM COM O PANO E ARREBENTAM; DO CORRIMÃO PARA BAIXO NADA MUDA (O JOGADOR SABE QUE É O MESMO LUGAR).",
		"  A LUA TORTA É A ÚNICA LUZ NOVA: ACENDE NO CÉU, ESQUENTA O MASTRO DA DIREITA E A BORDA DO PÚBLICO; A LUA DE VERDADE (FRIA) SÓ VOLTA QUANDO O COELHO PERDE.",
		"AINDA PEDE ARTISTA HUMANO: O PANO SUBINDO COM DOBRAS DE VERDADE (AQUI É O PANO DA 10A DESLOCADO EM 5 PASSOS), A LUA TORTA DE PERTO, OS DESENHOS DAS CARTAS E A PÁGINA DO ÁLBUM.",
	]
	for i in notes.size():
		nota(im, notes[i], 14, y + i * 11)
	y += notes.size() * 11 + 10
	var out: Image = im.get_region(Rect2i(0, 0, W, y))
	out.save_png(MOCK + "fase10b_pecas.png")
	print("prancha: ", W, "x", y)
