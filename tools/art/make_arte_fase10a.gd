extends SceneTree
## Fase 10a (Diretor de Arte): o resto da arte da CHAVE MUNDIAL (docs/fases/fase10a-design.md). PLACEHOLDER gerado por
## código, tudo original, só a paleta de 45 (pixel_lib.gd), sem alfa parcial (luz = andar na rampa com dither), sem modulate.
## Rodar headless de uma pasta temporária com project.godot vazio (não importa o projeto):
##   godot --headless --path <tmp_vazio> --script <repo>/tools/art/make_arte_fase10a.gd -- <repo> [--no-assets]
## Grava (ids e notas em tools/art/fase10a_pecas.json; o manifest NÃO é mexido aqui):
##   chave_mundial/arena_ginasio_rua9_*.png   GINÁSIO DA RUA 9 (momento do Nonato): camadas de arena acesas e apagadas,
##                                            a sequência das 5 luzes acendendo, a lâmpada piscando, cadeiras que aplaudem
##   chave_mundial/arena_noite_mundial_*.png  TERRAÇO DO SHOPPING FECHADO (arena da chave), com a fileira de cadeiras da
##                                            beira do ringue e o lugar do coelho; neon que falha; o lençol do Magno
##   chave_mundial/capivarao_bust*.png        busto do Capivarão (5 expressões) e a moldura de cortiça
##   chave_mundial/comic/*.png                capa do álbum, páginas do Magno e do Nonato (normal e rara), página que falta
##   ui/*.png                                 ícones (chave, pista, passivas, estilos, álbum) e a chave de 3 degraus
##   docs/arte/mockups/fase10a_pecas.png      prancha de conferência

var R := ""
var OUT := ""
var MOCK := ""
var NO_ASSETS := false
var L
var F := {}
var META := {}
var CHECKS := []

# ---------------------------------------------------------------- geometria do ringue (a mesma de todas as arenas)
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

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	R = args[0].replace("\\", "/").trim_suffix("/") + "/"
	NO_ASSETS = args.has("--no-assets")
	OUT = R + "assets/sprites/"
	MOCK = R + "docs/arte/mockups/"
	L = load(R + "tools/art/pixel_lib.gd").new()
	make_ginasio()
	make_terraco()
	make_lencol()
	make_capivarao()
	make_comics()
	make_icons()
	make_bracket()
	make_hood_spots()
	paleta_check()
	if not NO_ASSETS:
		var f := FileAccess.open(R + "tools/art/fase10a_pecas.json", FileAccess.WRITE)
		f.store_string(JSON.stringify(META, "\t", true))
		f.close()
	prancha()
	for c in CHECKS:
		print(c)
	print("10a: ", META.size(), " peças", " (não gravadas)" if NO_ASSETS else "")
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

## Peça que reaproveita um arquivo que já existe (sem PNG novo).
func reuse(id: String, rel: String, size: Array, frames: int, extra: Dictionary) -> void:
	var m := {"rel": rel, "frame_size": size, "frames": frames, "fps": 0.0, "pivot": [0, 0], "reuse": true}
	for k in extra:
		m[k] = extra[k]
	META[id] = m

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

func load_png(p: String) -> Image:
	var im := Image.load_from_file(p)
	im.convert(Image.FORMAT_RGBA8)
	return im

func ol(src: Image, c = "ink") -> Image:
	var o: Image = L.outlined(src, c)
	var out: Image = L.blank(src.get_width(), src.get_height())
	out.blit_rect(o, Rect2i(1, 1, src.get_width(), src.get_height()), Vector2i.ZERO)
	return out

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

func cat_stamp(img: Image, x: int, y: int, c := "r2") -> void:
	pmap(img, x, y, ["#...#", "##.##", "#####", "#.#.#", ".###."], {"#": c})

func clear_rect(im: Image, r: Rect2i) -> void:
	var rr := r.intersection(Rect2i(Vector2i.ZERO, im.get_size()))
	if rr.has_area():
		im.fill_rect(rr, Color(0, 0, 0, 0))

func check_hud(img: Image, nome: String) -> void:
	var bad := 0
	for y in 46:
		for x in 640:
			if not img.get_pixel(x, y).is_equal_approx(L.C.ink):
				bad += 1
	CHECKS.append("%s: faixa do HUD (y 0..45) px fora do ink = %d" % [nome, bad])

func check_front(frames: Array, nome: String) -> void:
	var bad := 0
	for im in frames:
		for y in im.get_height():
			for x in range(138, 503):
				if im.get_pixel(x, y).a > 0.0:
					bad += 1
	CHECKS.append("%s: px no meio (x 138..502) = %d" % [nome, bad])

func check_ropes(img: Image, nome: String) -> void:
	var bad := 0
	for y in img.get_height():
		for x in range(200, 441):
			if img.get_pixel(x, y).a > 0.0:
				bad += 1
	CHECKS.append("%s: px no chão livre (x 200..440) = %d" % [nome, bad])

## Toda cor de toda peça tem que estar na paleta (nada de alfa parcial).
func paleta_check() -> void:
	var ok := {}
	for k in L.PAL_HEX:
		ok[(L.C[k] as Color).to_html(false)] = true
	var bad := []
	for id in F:
		var n := 0
		for im in F[id]:
			for y in im.get_height():
				for x in im.get_width():
					var c: Color = im.get_pixel(x, y)
					if c.a == 0.0:
						continue
					if c.a < 1.0 or not ok.has(c.to_html(false)):
						n += 1
		if n > 0:
			bad.append("%s(%d)" % [id, n])
	CHECKS.append("paleta: peças com cor fora da paleta ou alfa parcial = %s" % (str(bad) if not bad.is_empty() else "0"))

# ------------------------------------------------------------------ ringue genérico (postes, cordas, lona)
## Desenha o ringue em `img` e as cordas laterais + postes da frente em `front` (a camada _ropes_side).
## st: {canvas: Callable(img,x,y), skirt: Callable(img), post: Callable(img, base, h, w, front), rope: [luz, sombra]}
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
	var rope: Array = st.rope
	for p in [Vector2i(int(round(xl_t)), CANVAS_TOP), Vector2i(int(round(xr_t)), CANVAS_TOP)]:
		(st.post as Callable).call(img, p, h_back, 3, false)
	for i in 3:
		var yb := CANVAS_TOP - int(round(h_back * ROPE_F[i]))
		var x0 := int(round(xl_t)) + 2
		var w := int(round(xr_t - xl_t)) - 3
		for x in range(x0, x0 + w):
			var sag := int(round(1.5 * sin(PI * float(x - x0) / w)))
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
			(st.post as Callable).call(tgt, Vector2i(xf, CANVAS_BOT), POST_H, 5, true)

func in_canvas(x: int, y: int) -> bool:
	if y < CANVAS_TOP or y > CANVAS_BOT:
		return false
	var t := float(y - CANVAS_TOP) / float(CANVAS_BOT - CANVAS_TOP)
	return x >= lerpf(x_at(XL_B, CANVAS_TOP), XL_B, t) and x <= lerpf(x_at(XR_B, CANVAS_TOP), XR_B, t)

# ================================================================== 1. GINÁSIO DA RUA 9 (momento do Nonato)
## O ginásio que ninguém mostra no mapa: parede de tábua escura, tesoura de madeira no teto, 5 lâmpadas de cúpula de
## lata (acendem uma por uma, da esquerda para a direita), janelas altas com a lua, a faixa velha GINÁSIO DA RUA 9,
## dois cartazes antigos, a fileira de cadeiras de madeira vazias num degrau de arquibancada (aplaudem batendo o
## assento), chão de tábua corrida e um ringue antigo (lona de algodão cru, postes de madeira, corda encapada).
## Sem relógio (pedido do dono). A luz é só rampa: base "apagada" e cada lâmpada acesa sobe 1 passo no facho e +1 na
## poça do chão (dither nas bordas), então a sequência 0..5 sai do mesmo desenho.
const G_LAMPS := [72, 196, 320, 444, 568]
const G_BULB_Y := 86
const G_RISER := 206          # piso do degrau das cadeiras
const G_FLOOR := 250          # chão atrás do ringue
const TXT_GYM := "GINÁSIO DA RUA 9"   # [ROT] faixa (já aprovada na amostra)

func g_wall(img: Image) -> void:
	L.R(img, 0, 0, 640, 360, "ink")
	# teto: forro de tábua e a tesoura de madeira
	for y in range(46, 60):
		for x in 640:
			P(img, x, y, "d1" if (x / 9 + y) % 7 != 0 else "ink")
	L.R(img, 0, 58, 640, 3, "br0")
	L.R(img, 0, 58, 640, 1, "br1")
	for k in 6:
		var x0 := k * 128 - 64
		L.line(img, x0, 58, x0 + 64, 47, "br0")
		L.line(img, x0 + 64, 47, x0 + 128, 58, "br0")
		L.line(img, x0 + 64, 47, x0 + 64, 58, "br0")
	# parede de tábua vertical (base apagada: br0 com veio, junta ink)
	for y in range(61, G_RISER):
		for x in 640:
			var c := "br0"
			var col := x % 12
			if col == 0:
				c = "ink"
			elif col == 1:
				c = "d1"
			elif hsh(x / 12, y / 5, 3) < 0.22 and col > 3 and col < 9:
				c = "d2"
			P(img, x, y, c)
	# rodatábua horizontal no meio da parede
	L.R(img, 0, 150, 640, 3, "ink")
	L.R(img, 0, 151, 640, 1, "br1")
	# janelas altas com a lua (só elas acesas com tudo apagado)
	for cx in [134, 258, 382, 506]:
		var wx: int = cx - 20
		L.R(img, wx - 2, 66, 44, 30, "ink")
		for y in range(68, 94):
			for x in range(wx, wx + 40):
				var c := "b0"
				if bayer(x, y) < 0.25 + 0.4 * float(94 - y) / 26.0:
					c = "b1"
				P(img, x, y, c)
		L.R(img, wx + 19, 68, 2, 26, "ink")
		L.R(img, wx, 80, 40, 1, "ink")
		for i in 6:
			P(img, wx + 3 + i * 7, 70 + (i * 5) % 9, "b2")
		L.R(img, wx - 3, 95, 46, 2, "br1")       # peitoril
	# lua só numa janela
	L.ellipse(img, 392.5, 75.5, 4.5, 4.5, "g3")
	L.ellipse(img, 394.5, 74.5, 3.0, 3.0, "cream")
	# faixa velha
	var fw: int = L.text_w(TXT_GYM, 1) + 22
	var fx0 := 320 - fw / 2
	L.line(img, fx0, 100, fx0 + 4, 104, "g1")
	L.line(img, fx0 + fw, 100, fx0 + fw - 4, 104, "g1")
	L.R(img, fx0, 104, fw, 15, "ink")
	L.R(img, fx0 + 1, 105, fw - 2, 13, "r0")
	L.R(img, fx0 + 1, 105, fw - 2, 1, "r1")
	for x in range(fx0 + 1, fx0 + fw - 1):
		if hsh(x, 1, 9) < 0.14:
			P(img, x, 105 + int(hsh(x, 2, 4) * 12.0), "r1")
	L.text_center(img, TXT_GYM, 320, 108, "cream", 1)
	# pontas rasgadas
	for i in 4:
		P(img, fx0 + 3 + i * 9, 119, "r0")
		P(img, fx0 + fw - 5 - i * 7, 119, "r0")
	# cartazes antigos (papel amarelado, desenho de 2 lutadores de guarda alta)
	g_poster(img, 34, 106, "1961")
	g_poster(img, 570, 106, "RUA 9")
	# flâmulas na corda entre os cartazes e a faixa
	for side in [[76, fx0 - 6], [fx0 + fw + 6, 564]]:
		var a: int = side[0]
		var b: int = side[1]
		for x in range(a, b):
			var sag := int(round(5.0 * sin(PI * float(x - a) / float(b - a))))
			P(img, x, 104 + sag, "g0")
			if (x - a) % 14 == 4:
				var cc: String = ["r1", "b1", "cream", "gr1"][((x - a) / 14) % 4]
				for j in 5:
					L.R(img, x - 2 + j / 2, 105 + sag + j, 5 - j, 1, cc)

func g_poster(img: Image, x: int, y: int, txt: String) -> void:
	L.R(img, x - 1, y - 1, 38, 48, "ink")
	L.R(img, x, y, 36, 46, "g2")
	for yy in range(y, y + 46):
		for xx in range(x, x + 36):
			if hsh(xx, yy, 5) < 0.08:
				P(img, xx, yy, "g1")
	L.R(img, x + 2, y + 2, 32, 9, "br1")
	L.text_center(img, txt, x + 18, y + 3, "g3", 1)
	# dois pugilistas antigos em silhueta, guarda alta, frente a frente
	for s in [-1, 1]:
		var cx: int = x + 18 + s * 7
		L.ellipse(img, cx + 0.5, y + 18.5, 2.5, 2.5, "d1")
		L.R(img, cx - 2, y + 21, 5, 10, "d1")
		L.R(img, cx - 2, y + 31, 2, 9, "d1")
		L.R(img, cx + 1, y + 31, 2, 9, "d1")
		L.R(img, cx - s * 3 - 1, y + 21, 3, 3, "d1")
		L.R(img, cx - s * 4 - 1, y + 19, 3, 3, "br1")   # luva
	L.R(img, x + 2, y + 42, 32, 2, "g1")
	# canto descolado
	P(img, x + 35, y, "ink")
	P(img, x + 34, y, "ink")
	P(img, x + 35, y + 1, "ink")

func g_riser(img: Image) -> void:
	# degrau da arquibancada (as cadeiras ficam em cima, na camada crowd_back)
	L.R(img, 0, G_RISER, 640, 2, "br1")
	for y in range(G_RISER + 2, G_FLOOR):
		var k := (y - G_RISER - 2) % 7
		L.R(img, 0, y, 640, 1, "ink" if k == 0 else ("br0" if k > 3 else "d2"))
	for x in range(30, 640, 64):
		L.R(img, x, G_RISER + 2, 2, G_FLOOR - G_RISER - 2, "ink")

func g_floor(img: Image) -> void:
	for y in range(G_FLOOR, 360):
		for x in 640:
			var row := (y - G_FLOOR) / 5
			var c := "br1"
			if (y - G_FLOOR) % 5 == 0:
				c = "br0"
			elif posmod(x + row * 23, 47) == 0:
				c = "br0"
			elif hsh(x / 6, row, 7) < 0.18:
				c = "br0" if bayer(x, y) < 0.5 else "br1"
			P(img, x, y, c)
	L.R(img, 0, G_FLOOR, 640, 1, "ink")

func g_skirt(img: Image) -> void:
	L.R(img, XL_B - 2, CANVAS_BOT + 1, XR_B - XL_B + 5, SKIRT_BOT - CANVAS_BOT, "ink")
	for y in range(CANVAS_BOT + 2, SKIRT_BOT):
		for x in range(XL_B - 1, XR_B + 2):
			var c := "r0"
			if y == CANVAS_BOT + 2:
				c = "cream"
			elif hsh(x / 3, y, 11) < 0.1:
				c = "r1"
			P(img, x, y, c)
	L.text_center(img, "RUA 9", 320, CANVAS_BOT + 5, "g3", 1)

func g_canvas(img: Image, x: int, y: int) -> void:
	# lona de algodão cru, gasta: g3 com manchas g2 e o círculo velho pintado no meio
	var c := "g2"
	if hsh(x / 4, y / 3, 21) < 0.16 and bayer(x, y) < 0.6:
		c = "g1"
	var e := Vector2((x - 320.0) / 46.0, (y - 300.0) / 13.0).length()
	if absf(e - 1.0) < 0.06:
		c = "r1" if bayer(x, y) < 0.7 else "g2"
	P(img, x, y, c)

func g_post(img: Image, base: Vector2i, h: int, w: int, front: bool) -> void:
	var x0 := base.x - w / 2
	L.R(img, x0 - 1, base.y - h - 2, w + 2, h + 3, "ink")
	L.R(img, x0, base.y - h - 1, w, h + 1, "br1")
	L.R(img, x0, base.y - h - 1, 1, h + 1, "br2")
	L.R(img, x0 + w - 1, base.y - h - 1, 1, h + 1, "br0")
	if front:
		# almofada de couro do canto, amarrada com fita de pano
		var top := base.y - h + 2
		var ph := int(h * 0.82)
		L.R(img, base.x - 5, top - 1, 11, ph + 2, "ink")
		L.R(img, base.x - 4, top, 9, ph, "br2")
		L.R(img, base.x - 4, top, 2, ph, "br3")
		L.R(img, base.x + 3, top, 2, ph, "br1")
		for k in [0.15, 0.5, 0.85]:
			L.R(img, base.x - 5, top + int(ph * k), 11, 2, "cream")
			L.R(img, base.x - 5, top + int(ph * k) + 1, 11, 1, "g2")
	else:
		for k in 3:
			L.R(img, x0 - 1, base.y - h + 2 + k * int(h * 0.3), w + 2, 2, "cream")
	L.R(img, x0 - 1, base.y - 1, w + 2, 2, "ink")

## Cadeira de madeira de frente (14x26), em cima do degrau. seat: 0 abaixado, 1 levantado (batendo), 2 abaixado com o
## risco de quem acabou de bater.
func g_chair(img: Image, x: int, y: int, seat: int) -> void:
	for yy in range(y - 26, y + 1):
		P(img, x, yy, "ink")
		P(img, x + 13, yy, "ink")
		P(img, x + 1, yy, "br2")
		P(img, x + 12, yy, "br1")
	for r in [y - 25, y - 19]:
		L.R(img, x, r - 1, 14, 6, "ink")
		L.R(img, x + 1, r, 12, 4, "br2")
		L.R(img, x + 1, r, 12, 1, "br3")
		L.R(img, x + 1, r + 3, 12, 1, "br1")
	if seat == 1:
		L.R(img, x + 1, y - 13, 12, 8, "ink")
		L.R(img, x + 2, y - 12, 10, 6, "br1")
		L.R(img, x + 2, y - 12, 10, 1, "br2")
		# risquinhos de movimento (subiu)
		for s in [-1, 1]:
			var bx := x + (-2 if s < 0 else 15)
			P(img, bx, y - 14, "cream")
			P(img, bx + s, y - 16, "white")
	else:
		L.R(img, x - 1, y - 9, 16, 4, "ink")
		L.R(img, x, y - 8, 14, 2, "br3")
		L.R(img, x, y - 6, 14, 1, "br1")
		if seat == 2:
			# PLÁ: estalinho em cima do assento
			for q in [[3, -12], [6, -14], [9, -12], [11, -11]]:
				P(img, x + q[0], y + q[1], "cream")
			P(img, x + 6, y - 15, "white")
	for yy in range(y - 4, y + 1):
		P(img, x + 2, yy, "br1")
		P(img, x + 11, yy, "br0")

## Luz das lâmpadas acesas (n = quantas, da esquerda para a direita) aplicada a qualquer camada; oy = y da camada.
func g_light(img: Image, n: int, oy: int) -> void:
	if n <= 0:
		return
	for y in img.get_height():
		var ay := y + oy
		if ay <= G_BULB_Y + 2:
			continue
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a == 0.0:
				continue
			var s := 0
			for i in n:
				var lx: float = G_LAMPS[i]
				var half := 5.0 + (ay - G_BULB_Y) * 0.36
				var d := absf(x - lx) / half
				if d < 1.0 and (d < 0.7 or bayer(x, ay) > (d - 0.7) / 0.3):
					s += 1
				if ay >= G_FLOOR - 4:
					var e := Vector2((x - lx) / 74.0, (ay - 306.0) / 26.0).length()
					if e < 1.0 and (e < 0.65 or bayer(x + 1, ay) > (e - 0.65) / 0.35):
						s += 1
			s = mini(s, 2)
			if s > 0:
				img.set_pixel(x, y, L.shade(c, s))

func g_bulbs(img: Image, n: int) -> void:
	for i in G_LAMPS.size():
		var x: int = G_LAMPS[i]
		for yy in range(46, G_BULB_Y - 6):
			P(img, x, yy, "d2")
		# cúpula de lata
		for j in 5:
			L.R(img, x - 2 - j, G_BULB_Y - 6 + j, 5 + j * 2, 1, "g1")
			P(img, x - 2 - j, G_BULB_Y - 6 + j, "g2")
		L.R(img, x - 7, G_BULB_Y - 1, 15, 1, "ink")
		g_bulb(img, x, G_BULB_Y, 2 if i < n else 0)

## estado: 0 apagada, 1 filamento piscando, 2 acesa
func g_bulb(img: Image, x: int, y: int, estado: int) -> void:
	if estado == 2:
		L.R(img, x - 2, y, 5, 2, "y1")
		L.R(img, x - 1, y, 3, 3, "y2")
		for q in [[-4, 1], [4, 1], [0, 4], [-3, 3], [3, 3]]:
			P(img, x + q[0], y + q[1], "y0")
	elif estado == 1:
		L.R(img, x - 2, y, 5, 2, "g1")
		L.R(img, x - 1, y, 3, 3, "g2")
		P(img, x, y + 1, "y1")
		P(img, x - 1, y + 1, "y0")
		P(img, x + 1, y + 1, "y0")
	else:
		L.R(img, x - 2, y, 5, 2, "d2")
		L.R(img, x - 1, y, 3, 3, "g0")
		P(img, x, y + 1, "g1")

var G_FRONT: Image

func g_bg_base() -> Image:
	var img: Image = L.blank(640, 360)
	g_wall(img)
	g_riser(img)
	g_floor(img)
	G_FRONT = L.blank(640, 360)
	ring(img, G_FRONT, {"canvas": g_canvas, "skirt": g_skirt, "post": g_post, "rope": ["cream", "g2"]})
	return img

func g_chairs_layer(f: int) -> Image:
	## 23 cadeiras no degrau; frame 0 e 1 alternam quem bate (aplauso sem gente). f = -1: todas abaixadas (apagado).
	var im: Image = L.blank(640, 100)
	var base := G_RISER - CROWD_Y
	for k in 23:
		var x := 4 + k * 27
		var seat := 0
		if f >= 0:
			var up := (k + f) % 2 == 0
			if k % 5 == 3:
				up = f == 0          # algumas fora do compasso (palma de quem chegou atrasado)
			seat = 1 if up else 2
		g_chair(im, x, base, seat)
		# sombra da cadeira no degrau
		for xx in range(x, x + 14):
			if bayer(xx, base + 1) < 0.5:
				P(im, xx, base + 1, "ink")
	return im

func g_front_layer(f: int) -> Image:
	## encostos das cadeiras da 1ª fila (de costas, bem perto), só nos cantos; f alterna o assento que pula
	var im: Image = L.blank(640, 48)
	var xs := [4, 40, 76, 106, 520, 556, 592]
	for i in xs.size():
		var x: int = xs[i]
		var y := 10 + (i % 2) * 3
		var bob := 1 if (f == 1 and i % 2 == 0) else 0
		y -= bob
		L.R(im, x - 1, y - 1, 30, 48, "ink")
		L.R(im, x, y, 28, 6, "br2")
		L.R(im, x, y, 28, 1, "br3")
		L.R(im, x, y + 5, 28, 1, "br1")
		L.R(im, x, y + 6, 28, 2, "ink")
		L.R(im, x, y + 8, 28, 6, "br2")
		L.R(im, x, y + 8, 28, 1, "br3")
		L.R(im, x, y + 13, 28, 1, "br1")
		L.R(im, x, y + 14, 28, 40, "ink")
		L.R(im, x + 2, y + 14, 2, 40, "br1")
		L.R(im, x + 24, y + 14, 2, 40, "br0")
		if f == 1 and i % 2 == 1:
			L.R(im, x + 6, y + 16, 16, 3, "br3")     # a ponta do assento que pulou
	for x in range(138, 503):
		for y in 48:
			im.set_pixel(x, y, Color(0, 0, 0, 0))
	return im

func make_ginasio() -> void:
	var base := g_bg_base()
	var seq := []
	for n in 6:
		var im: Image = base.duplicate()
		g_light(im, n, 0)
		g_bulbs(im, n)
		seq.append(im)
	check_hud(seq[5], "arena_ginasio_rua9_bg")
	var note_lay := "Mesmas camadas e posições das outras arenas (fight_layout): _bg em 0,0; _crowd_back em 0,180; _crowd_front em 0,312; _ropes_side em 0,196. Ringue na geometria de sempre (lona y 262..342, x 104..536), chão livre x 200..440, pés em y 318."
	save_sheet("arena_ginasio_rua9_bg", "chave_mundial/arena_ginasio_rua9_bg.png", [seq[5]], 0.0,
		{"pos": [0, 0], "note": "Fase 10a: GINÁSIO DA RUA 9 com as 5 lâmpadas acesas (o fim do momento do Nonato e, se o Programador quiser, a arena da luta dele: prefixo arena_ginasio_rua9). Sem relógio. " + note_lay})
	save_sheet("arena_ginasio_rua9_dark_bg", "chave_mundial/arena_ginasio_rua9_dark_bg.png", [seq[0]], 0.0,
		{"pos": [0, 0], "note": "Fase 10a: o ginásio APAGADO (só a lua nas janelas altas): o começo do momento. Convenção _dark_ (igual à arena_mundial_dark): trocar as 4 camadas ao mesmo tempo, sem modulate."})
	save_sheet("ginasio_rua9_lights", "chave_mundial/ginasio_rua9_lights.png", seq, 0.0,
		{"pos": [0, 0], "anim": {"apagado": [0], "acendendo": [1, 2, 3, 4, 5]},
		"note": "Fase 10a: as LUZES ACENDENDO UMA POR UMA, da esquerda para a direita. Quadro n = n lâmpadas acesas (0 = arena_ginasio_rua9_dark_bg, 5 = arena_ginasio_rua9_bg). Usar no lugar do _bg durante o momento (lights_1961: max_s 4,0 / short_s 2,0): ~0,5 s por lâmpada na 1ª vez, ~0,3 s depois; antes de cada uma, 0,15 s de ginasio_rua9_bulb quadro 1 (piscando) na posição dela. Só tela, a luta é a mesma."})
	var bulb: Array = []
	for e in 2:
		var b: Image = L.blank(9, 6)
		g_bulb(b, 4, 0, e)
		bulb.append(b)
	var spots := []
	for x in G_LAMPS:
		spots.append([x - 4, G_BULB_Y])
	save_sheet("ginasio_rua9_bulb", "chave_mundial/ginasio_rua9_bulb.png", bulb, 0.0,
		{"anim": {"apagada": [0], "piscando": [1, 0, 1]}, "spots": spots,
		"note": "Fase 10a: a lâmpada que vai acender PISCANDO (9x6, canto de cima à esquerda nos spots, um por lâmpada, na ordem). Desenhar por cima do quadro atual de ginasio_rua9_lights e tirar quando o quadro seguinte entra."})
	var lit_cb := []
	var dark_cb := []
	for f in 2:
		var cb := g_chairs_layer(f)
		g_light(cb, 5, CROWD_Y)
		lit_cb.append(cb)
		dark_cb.append(g_chairs_layer(-1))
	save_sheet("arena_ginasio_rua9_crowd_back", "chave_mundial/arena_ginasio_rua9_crowd_back.png", lit_cb, 4.0,
		{"pos": [0, CROWD_Y], "note": "Fase 10a: as CADEIRAS VAZIAS QUE APLAUDEM (23 cadeiras de madeira no degrau; quadro 0 e 1 alternam o assento que bate, com o estalinho; algumas fora do compasso). Tocar [0,1] como o público. Acesas (luz das 5 lâmpadas já aplicada)."})
	save_sheet("arena_ginasio_rua9_dark_crowd_back", "chave_mundial/arena_ginasio_rua9_dark_crowd_back.png", dark_cb, 0.0,
		{"pos": [0, CROWD_Y], "note": "Fase 10a: as cadeiras paradas no escuro (assento abaixado), enquanto as luzes não acabaram de acender. Trocar pela acesa quando a 5ª lâmpada acender: aí elas 'aparecem em fileira' e começam a aplaudir."})
	var lit_cf := []
	var dark_cf := []
	for f in 2:
		var cf := g_front_layer(f)
		g_light(cf, 5, FRONT_Y)
		lit_cf.append(cf)
		dark_cf.append(g_front_layer(0))
	check_front(lit_cf, "arena_ginasio_rua9_crowd_front")
	save_sheet("arena_ginasio_rua9_crowd_front", "chave_mundial/arena_ginasio_rua9_crowd_front.png", lit_cf, 4.0,
		{"pos": [0, FRONT_Y], "note": "Fase 10a: encostos da 1ª fila de cadeiras (de costas, perto da câmera), só nos cantos (x < 138 e x > 502). Quadro 1: duas pulam e a ponta do assento aparece."})
	save_sheet("arena_ginasio_rua9_dark_crowd_front", "chave_mundial/arena_ginasio_rua9_dark_crowd_front.png", dark_cf, 0.0,
		{"pos": [0, FRONT_Y], "note": "Fase 10a: a 1ª fila no escuro (parada)."})
	var ropes_lit: Image = G_FRONT.duplicate()
	g_light(ropes_lit, 5, 0)
	var rl: Image = ropes_lit.get_region(Rect2i(0, ROPES_Y, 640, SKIRT_BOT - ROPES_Y))
	var rd: Image = G_FRONT.get_region(Rect2i(0, ROPES_Y, 640, SKIRT_BOT - ROPES_Y))
	check_ropes(rl, "arena_ginasio_rua9_ropes_side")
	save_sheet("arena_ginasio_rua9_ropes_side", "chave_mundial/arena_ginasio_rua9_ropes_side.png", [rl], 0.0,
		{"pos": [0, ROPES_Y], "note": "Fase 10a: cordas laterais encapadas e postes de madeira da frente com a almofada de couro, por cima dos lutadores (z 330), como nas outras arenas."})
	save_sheet("arena_ginasio_rua9_dark_ropes_side", "chave_mundial/arena_ginasio_rua9_dark_ropes_side.png", [rd], 0.0,
		{"pos": [0, ROPES_Y], "note": "Fase 10a: as cordas no escuro."})

# ================================================================== 2. TERRAÇO DO SHOPPING FECHADO (arena da chave)
## arena_noite_mundial [ROT: TERRAÇO DO SHOPPING FECHADO]: o estacionamento do teto de um shopping fechado à noite.
## Céu com a cidade grande no fundo, o letreiro de neon que falha (SHOPPING GOSTO DO MUNDO, aceso só "STO DO" e
## "NDO"), escada rolante parada com a corrente e o cone, carrinhos de compras empilhados, poste de luz de sódio (um
## queimado), chão de concreto com faixa amarela de vaga e poça refletindo o neon. Ringue de evento: lona vinho com o
## globo gasto, postes com fita zebrada de garagem. Na beira do ringue (direita), a fileira de 3 cadeiras dobráveis:
## a do meio é o lugar do COELHO (vazia no fundo; o coelho do Artista senta por cima). Público pouco: gente de capuz e
## gente de longe, de mala. Na frente: carrinhos (esquerda) e o vigia dormindo na cadeira.
const T_SIGN_Y := 58
const SIGN_TXT := "SHOPPING GOSTO DO MUNDO"
const SIGN_LIT := "           STO DO   NDO"     # o que acende (mesma posição das letras: STO DO + NDO)
const COELHO_CHAIR_X := 582
const COELHO_FLOOR := 336

func t_sky(img: Image, rng: RandomNumberGenerator) -> void:
	for y in range(46, 200):
		for x in 640:
			var t := float(y - 46) / 154.0
			var c := "ink"
			if bayer(x, y) < t * 1.2 - 0.1:
				c = "d1"
			if bayer(x, y) < t * 0.7 - 0.35:
				c = "b0"
			P(img, x, y, c)
	for i in 60:
		var sx := rng.randi_range(0, 639)
		var sy := rng.randi_range(48, 120)
		P(img, sx, sy, "g2" if i % 3 else "cream")

func t_city(img: Image, rng: RandomNumberGenerator) -> void:
	# prédios altos ao fundo (escala de cidade grande), janelas acesas aqui e ali
	var x := 0
	while x < 640:
		var w := rng.randi_range(18, 44)
		var h := rng.randi_range(40, 120)
		var top := 200 - h
		var far := rng.randf() < 0.5
		L.R(img, x, top, w, h, "d1" if far else "d2")
		L.R(img, x, top, 1, h, "ink")
		if not far and rng.randf() < 0.4:
			L.R(img, x + w / 2, top - 8, 1, 8, "g0")
			P(img, x + w / 2, top - 9, "r2")
		for wy in range(top + 4, 196, 5):
			for wx in range(x + 3, x + w - 2, 4):
				var r := rng.randf()
				if r < 0.16:
					L.R(img, wx, wy, 2, 2, "y0" if r < 0.1 else "b2")
		x += w + rng.randi_range(-4, 2)

func t_sign(img: Image) -> void:
	# estrutura de ferro no telhado e o letreiro (letra escala 2); acesas = r2/r3 com halo r1; apagadas = tubo g0
	var tw: int = L.text_w(SIGN_TXT, 2)
	var x0 := 40
	var y0 := T_SIGN_Y + 8
	L.R(img, x0 - 6, y0 + 18, tw + 12, 3, "st0")
	for k in range(0, tw + 12, 24):
		L.line(img, x0 - 6 + k, y0 + 21, x0 + 6 + k, y0 + 60, "st0")
		L.line(img, x0 + 6 + k, y0 + 21, x0 - 6 + k, y0 + 60, "st0")
	L.R(img, x0 - 6, y0 + 58, tw + 12, 2, "st0")
	var cx := x0
	for i in SIGN_TXT.length():
		var ch := SIGN_TXT[i]
		var lit := i < SIGN_LIT.length() and SIGN_LIT[i] != " "
		var tmp: Image = L.blank(14, 18)
		L.text(tmp, ch, 0, 2, "r3" if lit else "g0", 2)
		for yy in 18:
			for xx in 14:
				if tmp.get_pixel(xx, yy).a > 0.0:
					if lit:
						for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
							var q: Vector2i = Vector2i(cx + xx, y0 + yy) + d
							if img.get_pixel(q.x, q.y) != L.C.r3 and img.get_pixel(q.x, q.y) != L.C.r2:
								P(img, q.x, q.y, "r1")
		for yy in 18:
			for xx in 14:
				if tmp.get_pixel(xx, yy).a > 0.0:
					P(img, cx + xx, y0 + yy, ("r3" if (xx + yy) % 3 else "r2") if lit else ("g0" if (xx + yy) % 4 else "g1"))
		cx += L.glyph_w(ch) * 2 + 2
	CHECKS.append("letreiro: x %d..%d" % [x0, cx])

func t_escalator(img: Image) -> void:
	# escada rolante parada subindo do andar de baixo (fundo à direita), com a corrente e o cone
	var a := Vector2i(456, 252)
	var b := Vector2i(560, 176)
	for i in 9:
		var t := float(i) / 8.0
		var p := Vector2(a).lerp(Vector2(b), t)
		L.R(img, int(p.x) - 2, int(p.y), 14, 10, "ink")
		L.R(img, int(p.x) - 1, int(p.y), 12, 2, "g1")
		L.R(img, int(p.x) - 1, int(p.y) + 2, 12, 1, "g0")
	for off in [0, 1, 2, 3, 4, 5, 6, 7]:
		L.line(img, a.x - 6, a.y + 8 - off, b.x - 6, b.y + 8 - off, "st1" if off < 6 else "st2")
	L.line(img, a.x - 8, a.y - 6, b.x - 8, b.y - 14, "ink")
	L.line(img, a.x - 8, a.y - 5, b.x - 8, b.y - 13, "d2")
	L.R(img, b.x - 8, b.y - 14, 34, 3, "ink")
	L.R(img, b.x + 12, b.y - 2, 30, 14, "st0")
	# corrente e cone
	for x in range(b.x - 2, b.x + 24):
		var sag := int(round(3.0 * sin(PI * float(x - b.x + 2) / 26.0)))
		P(img, x, b.y - 4 + sag, "y0" if (x / 2) % 2 == 0 else "ink")
	pmap(img, b.x + 26, b.y - 10, ["..#..", "..r..", ".rWr.", ".rrr.", "rWWWr", "rrrrr", "#####"], {"#": "ink", "r": "r2", "W": "white"})

func t_parapet(img: Image) -> void:
	# mureta do terraço
	L.R(img, 0, 196, 640, 2, "g0")
	L.R(img, 0, 198, 640, 10, "d2")
	for x in range(0, 640, 32):
		L.R(img, x, 198, 1, 10, "d1")
	L.R(img, 0, 208, 640, 1, "ink")

func t_floor(img: Image) -> void:
	# concreto do estacionamento com faixas de vaga amarelas gastas e poças que refletem o neon
	for y in range(209, 360):
		for x in 640:
			var c := "d2"
			if hsh(x / 3, y / 2, 13) < 0.14:
				c = "d1"
			elif bayer(x, y) < 0.08:
				c = "g0"
			P(img, x, y, c)
	for k in 6:
		var xb := -40 + k * 150
		for y in range(212, 360):
			var xx := int(round(x_at(xb, y)))
			if (y / 6) % 4 != 3:
				P(img, xx, y, "y0" if bayer(xx, y) < 0.6 else "br2")
				P(img, xx + 1, y, "br2")
	for pd in [[70, 300, 34, 5], [590, 238, 22, 3], [40, 232, 18, 3]]:
		for y in range(pd[1] - pd[3], pd[1] + pd[3] + 1):
			for x in range(pd[0] - pd[2], pd[0] + pd[2] + 1):
				var e := Vector2((x - pd[0]) / float(pd[2]), (y - pd[1]) / float(pd[3])).length()
				if e <= 1.0:
					P(img, x, y, "b0" if e > 0.8 else "d1")
					if hsh(x, y, 2) < 0.08:
						P(img, x, y, "r1")       # neon refletido

func cart(img: Image, x: int, y: int, k := 1.0) -> void:
	## carrinho de compras de lado (cesto em grade, alça, rodinhas); x,y = canto de baixo à esquerda (rodas no chão)
	var w := int(26 * k)
	var h := int(16 * k)
	var top := y - int(8 * k) - h
	for yy in range(top, top + h):
		var ins := int((yy - top) * 0.3)
		L.R(img, x + ins, yy, w - ins, 1, "ink")
	for yy in range(top + 1, top + h - 1, 3):
		var ins2 := int((yy - top) * 0.3)
		L.R(img, x + ins2 + 1, yy, w - ins2 - 2, 1, "st2")
	for xx in range(x + 2, x + w - 1, 3):
		L.line(img, xx, top + 1, xx + 2, top + h - 2, "st1")
	L.R(img, x, top, w, 1, "st3")
	L.line(img, x + w - 1, top, x + w + int(5 * k), top - int(6 * k), "st2")
	L.R(img, x + w + int(3 * k), top - int(7 * k), int(5 * k), 2, "r1")
	L.line(img, x + int(5 * k), top + h, x + int(4 * k), y - 2, "st1")
	L.line(img, x + w - int(4 * k), top + h, x + w - int(3 * k), y - 2, "st1")
	L.R(img, x + int(4 * k) - 1, top + h, w - int(6 * k), 1, "st1")
	for wx in [x + int(4 * k), x + w - int(3 * k)]:
		L.R(img, wx - 1, y - 2, 3, 2, "ink")

func t_lamp_post(img: Image, x: int, lit: bool) -> void:
	L.R(img, x - 1, 120, 3, 92, "ink")
	L.R(img, x, 120, 1, 92, "st1")
	L.R(img, x - 1, 118, 16, 3, "ink")
	L.R(img, x + 10, 121, 7, 3, "ink")
	L.R(img, x + 11, 121, 5, 2, "y1" if lit else "g0")

func t_skirt(img: Image) -> void:
	L.R(img, XL_B - 2, CANVAS_BOT + 1, XR_B - XL_B + 5, SKIRT_BOT - CANVAS_BOT, "ink")
	for y in range(CANVAS_BOT + 2, SKIRT_BOT):
		for x in range(XL_B - 1, XR_B + 2):
			var stripe := posmod(x + y, 12) < 6
			var c := "d1"
			if y > CANVAS_BOT + 4 and y < SKIRT_BOT - 3:
				c = "y0" if stripe else "ink"
				if hsh(x / 2, y, 31) < 0.12:
					c = "d2"
			P(img, x, y, c)

func t_canvas(img: Image, x: int, y: int) -> void:
	var c := "r1" if bayer(x, y) < 0.85 else "r0"
	if posmod(x * 2 + y * 5, 67) == 0:
		c = "r0"
	# globo gasto pintado no meio (círculo, equador e meridiano)
	var e := Vector2((x - 320.0) / 40.0, (y - 300.0) / 12.0)
	var d := e.length()
	if absf(d - 1.0) < 0.07 or (d < 1.0 and (absi(y - 300) == 0 or absf(e.x * 2.2) < 0.08 or absf(absf(e.x) - 0.55 * sqrt(maxf(0.0, 1.0 - e.y * e.y))) < 0.05)):
		c = "cream" if hsh(x, y, 17) > 0.25 else "r2"
	P(img, x, y, c)

func t_post(img: Image, base: Vector2i, h: int, w: int, front: bool) -> void:
	var x0 := base.x - w / 2
	L.R(img, x0 - 1, base.y - h - 2, w + 2, h + 3, "ink")
	L.R(img, x0, base.y - h - 1, w, h + 1, "st1")
	L.R(img, x0, base.y - h - 1, 1, h + 1, "st2")
	L.R(img, x0 + w - 1, base.y - h - 1, 1, h + 1, "st0")
	if front:
		# almofada enrolada em fita zebrada amarela e preta
		var top := base.y - h + 2
		var ph := int(h * 0.82)
		L.R(img, base.x - 5, top - 1, 11, ph + 2, "ink")
		for y in range(top, top + ph):
			for x in range(base.x - 4, base.x + 5):
				P(img, x, y, "y0" if posmod(y - x, 8) < 4 else "d1")
		L.R(img, base.x - 4, top, 1, ph, "y1")
	else:
		for k in 3:
			for x in range(x0, x0 + w):
				P(img, x, base.y - h + 4 + k * int(h * 0.3), "y0")
	L.R(img, x0 - 1, base.y - 1, w + 2, 2, "ink")

## Cadeira dobrável de beira de ringue (de frente, 16 px de largura), a mesma da amostra aprovada. x0 = canto esquerdo.
func ringside_chair(im: Image, x0: int, fl: int) -> void:
	for y in range(fl - 1, fl + 2):
		for x in range(x0 - 3, x0 + 19):
			var e := Vector2((x - x0 - 7.5) / 11.0, (y - fl) / 1.8).length()
			if e <= 1.0:
				shd(im, x, y, -2)
	for yy in range(fl - 10, fl + 1):
		P(im, x0 + 2, yy, "st0")
		P(im, x0 + 13, yy, "st0")
	L.R(im, x0, fl - 27, 16, 12, "ink")
	L.R(im, x0 + 1, fl - 26, 14, 10, "r0")
	L.R(im, x0 + 1, fl - 26, 14, 1, "r1")
	L.R(im, x0 + 2, fl - 24, 12, 1, "r1")
	for yy in range(fl - 16, fl - 10):
		P(im, x0 + 1, yy, "st1")
		P(im, x0 + 14, yy, "st0")
	L.R(im, x0 - 1, fl - 12, 18, 4, "ink")
	L.R(im, x0, fl - 11, 16, 1, "st3")
	L.R(im, x0, fl - 10, 16, 1, "st2")
	for yy in range(fl - 8, fl + 1):
		P(im, x0, yy, "ink")
		P(im, x0 + 1, yy, "st2")
		P(im, x0 + 14, yy, "st1")
		P(im, x0 + 15, yy, "ink")
	L.R(im, x0 + 1, fl - 3, 14, 1, "st0")

func person(img: Image, x: int, feet: int, h: int, kind: String, rim: String, arm: int) -> void:
	## figura de costas para nós, olhando o ringue, sem rosto. kind: hood (capuz), mala (gente de longe: boné, mala de
	## rodinha), flag (bandeirinha de país inventado)
	var top := feet - h
	var hr := maxi(4, h / 9)
	var cy := top + hr
	var body := "d1" if kind == "hood" else "d2"
	L.ellipse(img, x + 0.5, cy + 0.5, hr + 0.5, hr + 1.0, "ink")
	L.ellipse(img, x + 0.5, cy + 0.5, hr - 0.5, hr, body)
	if kind != "hood":
		L.R(img, x - hr, cy - hr, hr * 2 + 1, 3, "ink")       # boné
		L.R(img, x - hr + 1, cy - hr, hr * 2 - 1, 2, ["b1", "gr1", "r1"][x % 3])
	var sw := hr * 3 + 2
	L.ellipse(img, x + 0.5, cy + hr + 3.5, sw / 2 + 0.5, 4, "ink")
	L.R(img, x - sw / 2, cy + hr + 3, sw + 1, feet - cy - hr - 2, "ink")
	L.ellipse(img, x + 0.5, cy + hr + 4.5, sw / 2 - 0.5, 3, body)
	L.R(img, x - sw / 2 + 1, cy + hr + 4, sw - 1, feet - cy - hr - 4, body)
	L.R(img, x + sw / 2, cy + hr, 1, (feet - cy - hr) / 2, rim)
	P(img, x + hr, cy - hr + 2, rim)
	if kind == "mala":
		var mx := x + sw / 2 + 2
		L.R(img, mx, feet - 14, 9, 13, "ink")
		L.R(img, mx + 1, feet - 13, 7, 11, ["p1", "b2", "gr2", "r2"][(x / 7) % 4])
		L.R(img, mx + 1, feet - 13, 7, 1, "cream")
		L.R(img, mx + 3, feet - 19, 1, 6, "st2")
		L.R(img, mx + 3, feet - 19, 4, 1, "st2")
		L.R(img, mx + 1, feet - 1, 2, 1, "g1")
		L.R(img, mx + 6, feet - 1, 2, 1, "g1")
	if kind == "flag" or arm == 1:
		L.line(img, x + sw / 2, cy + hr + 2, x + sw / 2 + 4, cy - hr - 4, "ink")
		L.line(img, x + sw / 2 + 1, cy + hr + 2, x + sw / 2 + 5, cy - hr - 4, body)
		if kind == "flag":
			L.line(img, x + sw / 2 + 5, cy - hr - 4, x + sw / 2 + 5, cy - hr - 14, "g2")
			L.R(img, x + sw / 2 + 6, cy - hr - 14, 7, 5, ["gr2", "y0", "b2", "p2"][(x / 5) % 4])
			L.R(img, x + sw / 2 + 6, cy - hr - 12, 7, 1, "white")
		else:
			L.R(img, x + sw / 2 + 3, cy - hr - 7, 3, 3, "ink")

var T_RING_MASK: Image
var T_FRONT: Image

func t_crowd_back() -> Array:
	var frames := []
	for f in 2:
		var im: Image = L.blank(640, 100)
		var rng := RandomNumberGenerator.new()
		rng.seed = 1010
		var x := 150
		while x < 470:
			var near := rng.randf() < 0.5
			var h := rng.randi_range(38, 46) if near else rng.randi_range(30, 36)
			var feet := (78 if near else 70) + rng.randi_range(0, 2)
			var r := rng.randf()
			var kind := "hood" if r < 0.5 else ("mala" if r < 0.8 else "flag")
			var arm := 1 if (f == 1 and rng.randf() < 0.4) else 0
			var bob := 1 if (f == 1 and arm == 0 and x % 3 == 0) else 0
			person(im, x, feet - bob, h, kind, "b1" if near else "d2", arm)
			x += rng.randi_range(16, 30)
		# os que ficam entre os carrinhos à esquerda
		for q in [[40, 66, 34, "mala"], [96, 72, 40, "hood"]]:
			person(im, q[0], q[1] - (1 if f == 1 and q[0] == 40 else 0), q[2], q[3], "b1", 1 if (f == 1 and q[0] == 96) else 0)
		for yy in 100:
			for xx in 640:
				if T_RING_MASK.get_pixel(xx, yy + CROWD_Y).a > 0.0:
					im.set_pixel(xx, yy, Color(0, 0, 0, 0))
		frames.append(im)
	return frames

func t_crowd_front() -> Array:
	## esquerda: carrinhos encaixados e o VIGIA dormindo na cadeira (quadro 1: a cabeça cai 1 px e o "z" muda);
	## direita: só a pontinha de um carrinho na borda (o canto da direita é da fileira do coelho)
	var frames := []
	for f in 2:
		var im: Image = L.blank(640, 48)
		cart(im, -6, 46, 1.4)
		cart(im, 4, 48, 1.4)
		cart(im, 14, 50, 1.4)
		# vigia: cadeira de plástico, quepe, braços cruzados, cabeça caída
		var vx := 92
		var vy := 46
		L.R(im, vx - 10, vy - 22, 22, 4, "ink")
		L.R(im, vx - 9, vy - 21, 20, 2, "g2")
		L.R(im, vx - 10, vy - 18, 2, 18, "ink")
		L.R(im, vx + 10, vy - 18, 2, 18, "ink")
		L.R(im, vx - 8, vy - 40, 18, 22, "ink")
		L.R(im, vx - 7, vy - 39, 16, 20, "b1")
		L.R(im, vx - 7, vy - 39, 2, 20, "b2")
		L.R(im, vx - 5, vy - 30, 12, 4, "b0")          # braços cruzados
		var hy := vy - 49 + (1 if f == 1 else 0)
		L.ellipse(im, vx + 1.5, hy + 4.5, 5.5, 5.5, "ink")
		L.ellipse(im, vx + 1.5, hy + 4.5, 4.5, 4.5, "sk1")
		L.R(im, vx - 4, hy - 1, 12, 4, "ink")
		L.R(im, vx - 3, hy, 10, 2, "b1")
		L.R(im, vx + 5, hy + 2, 5, 1, "ink")             # aba
		L.R(im, vx + 1, hy, 2, 1, "y1")                  # distintivo
		var zx := vx + 12
		var zy := hy - 6 - (2 if f == 1 else 0)
		L.text(im, "z" if f == 0 else "Z", zx, zy, "g3", 1)
		cart(im, 618, 46, 1.4)
		for x in range(138, 503):
			for y in 48:
				im.set_pixel(x, y, Color(0, 0, 0, 0))
		frames.append(im)
	return frames

func make_terraco() -> void:
	var img: Image = L.blank(640, 360)
	var rng := RandomNumberGenerator.new()
	rng.seed = 10010
	L.R(img, 0, 0, 640, 360, "ink")
	t_sky(img, rng)
	t_city(img, rng)
	t_sign(img)
	t_parapet(img)
	t_floor(img)
	t_lamp_post(img, 24, true)
	t_lamp_post(img, 610, false)
	t_escalator(img)
	# carrinhos empilhados no fundo (atrás do ringue, à esquerda) e na direita
	for i in 4:
		cart(img, 14 + i * 7, 236, 1.0)
	for i in 3:
		cart(img, 34 + i * 7, 218 + 6, 0.8)
	for i in 3:
		cart(img, 560 + i * 7, 258, 1.0)
	# luz de serviço: a poça do refletor no ringue e o resto mais escuro
	L.light(img, Rect2i(0, 209, 640, 151), Vector2(320, 300), 300.0, 1.5, 1.6, -1, 1, 1.0)
	var ringl: Image = L.blank(640, 360)
	T_FRONT = L.blank(640, 360)
	ring(ringl, T_FRONT, {"canvas": t_canvas, "skirt": t_skirt, "post": t_post, "rope": ["white", "g2"]})
	L.light(ringl, Rect2i(0, CANVAS_TOP, 640, SKIRT_BOT - CANVAS_TOP + 1), Vector2(320, 296), 250.0, 1.6, 1.4, -1, 1, 1.1)
	img.blend_rect(ringl, Rect2i(0, 0, 640, 360), Vector2i.ZERO)
	T_RING_MASK = ringl
	# a fileira da beira do ringue: vazia, a do COELHO, vazia
	for x0 in [COELHO_CHAIR_X - 20, COELHO_CHAIR_X, COELHO_CHAIR_X + 20]:
		ringside_chair(img, x0, COELHO_FLOOR)
	check_hud(img, "arena_noite_mundial_bg")
	var lay := "Mesmas camadas e posições das outras arenas (_bg 0,0; _crowd_back 0,180; _crowd_front 0,312; _ropes_side 0,196). Lona y 262..342, chão livre x 200..440, pés em y 318."
	save_sheet("arena_noite_mundial_bg", "chave_mundial/arena_noite_mundial_bg.png", [img], 0.0,
		{"pos": [0, 0], "coelho_seat": {"chair_x0": COELHO_CHAIR_X, "floor_y": COELHO_FLOOR, "seat_top_y": COELHO_FLOOR - 11,
			"draw": "coelho (Artista de Personagens) com a base das coxas em y = seat_top_y, centro x = chair_x0 + 8; z entre o _bg e o _crowd_front (nada da arena passa na frente dele)"},
		"note": "Fase 10a: arena da CHAVE MUNDIAL, TERRAÇO DO SHOPPING FECHADO [ROT arena_noite_mundial_name]. Letreiro SHOPPING GOSTO DO MUNDO aceso só em STO DO / NDO, escada rolante parada com corrente e cone, carrinhos empilhados, poste de sódio (o da direita queimado), vaga amarela, poça com neon. Ringue de evento: lona vinho com o globo gasto, almofada de fita zebrada. Na beira do ringue (direita) a fileira de 3 cadeiras dobráveis da amostra aprovada; a do meio é o LUGAR DO COELHO (desenhado vazio). " + lay})
	var cb := t_crowd_back()
	save_sheet("arena_noite_mundial_crowd_back", "chave_mundial/arena_noite_mundial_crowd_back.png", cb, 4.0,
		{"pos": [0, CROWD_Y], "note": "Fase 10a: pouca gente atrás do ringue: gente de capuz da cidade e GENTE DE LONGE (boné, mala de rodinha, bandeirinha de país inventado). Quadro 1: braços sobem. Recortado onde o ringue fica na frente."})
	var cf := t_crowd_front()
	check_front(cf, "arena_noite_mundial_crowd_front")
	save_sheet("arena_noite_mundial_crowd_front", "chave_mundial/arena_noite_mundial_crowd_front.png", cf, 2.0,
		{"pos": [0, FRONT_Y], "note": "Fase 10a: na frente, à esquerda, carrinhos encaixados e o VIGIA DORMINDO na cadeira (quadro 1: a cabeça cai 1 px, o z vira Z). À direita só a ponta de um carrinho na borda: o canto da direita é da fileira do coelho, nada passa na frente dele."})
	var rs: Image = T_FRONT.get_region(Rect2i(0, ROPES_Y, 640, SKIRT_BOT - ROPES_Y))
	check_ropes(rs, "arena_noite_mundial_ropes_side")
	save_sheet("arena_noite_mundial_ropes_side", "chave_mundial/arena_noite_mundial_ropes_side.png", [rs], 0.0,
		{"pos": [0, ROPES_Y], "note": "Fase 10a: cordas brancas laterais e os postes da frente com a fita zebrada, por cima dos lutadores (z 330)."})
	# neon que falha: só as letras "NDO" (e o halo) apagam e voltam
	var nx := 40
	for i in SIGN_TXT.length():
		if i == 20:
			break
		nx += L.glyph_w(SIGN_TXT[i]) * 2 + 2
	var nw := 0
	for i in range(20, SIGN_TXT.length()):
		nw += L.glyph_w(SIGN_TXT[i]) * 2 + 2
	var reg := Rect2i(nx - 1, T_SIGN_Y + 7, nw + 2, 20)
	var on: Image = img.get_region(reg)
	var off: Image = on.duplicate()
	for y in off.get_height():
		for x in off.get_width():
			var c := off.get_pixel(x, y)
			if c == L.C.r3 or c == L.C.r2:
				off.set_pixel(x, y, L.C.g0 if (x + y) % 4 else L.C.g1)
			elif c == L.C.r1:
				off.set_pixel(x, y, img.get_pixel(reg.position.x + x, reg.position.y + y - 1) if false else L.C.d1)
	save_sheet("arena_noite_mundial_neon", "chave_mundial/arena_noite_mundial_neon.png", [on, off], 0.0,
		{"pos": [reg.position.x, reg.position.y], "anim": {"falha": [0, 1, 0, 0, 1, 0]},
		"note": "Fase 10a (opcional): o NEON QUE FALHA. Recorte do letreiro na posição exata (quadro 0 = aceso, igual ao _bg; quadro 1 = 'NDO' apagado). Piscar de vez em quando (ex.: a cada 3..6 s, a sequência falha a 8 qps). Sem ele o _bg já funciona."})
	# a troca do lençol: a arena 'muda de lugar' por 1 s = as 4 camadas do Ringue da Lua (já existem)
	reuse("arena_noite_mundial_swap", "ringue/arena_ringue_bg.png", [640, 360], 1,
		{"note": "Fase 10a: momento do Magno (moment.sheet, sheet_s 1,0): com o lençol cobrindo tudo (fx_world_sheet quadro 1), trocar as 4 camadas da arena pelas do RINGUE DA LUA (arena_ringue_bg/_crowd_back/_crowd_front/_ropes_side, que já existem) e, no quadro 2, voltar para as arena_noite_mundial_*. Sem arte nova."})

# ================================================================== 2b. o LENÇOL do Magno cobrindo o ringue
## fx_world_sheet: o lençol de mágico (branco/creme com as estrelas roxas do forro da casaca) que sai da cartola e cobre
## o ringue inteiro e os dois lutadores. 4 quadros, 460x176 em (90,184): 0 subindo em arco da esquerda (de onde o Magno
## está), 1 cúpula cobrindo tudo (aqui a arena troca de lugar), 2 levantando (pés aparecem), 3 voando embora com brilho.
const SHEET_W := 460
const SHEET_H := 176
const SHEET_POS := Vector2i(90, 184)

func sheet_shape(im: Image, top: int, bot: int, lft: int, rgt: int, wave: float, ph: float) -> void:
	var cx := (lft + rgt) / 2.0
	var hw := (rgt - lft) / 2.0
	for y in range(maxi(top, 0), mini(bot + 6, SHEET_H)):
		for x in range(maxi(lft - 4, 0), mini(rgt + 5, SHEET_W)):
			var dx := (x - cx) / hw
			if absf(dx) > 1.0:
				continue
			var dome_top := top + (bot - top) * 0.42 * (1.0 - sqrt(maxf(0.0, 1.0 - dx * dx)))
			var hem := bot + wave * sin(x * 0.11 + ph) + (wave * 0.6) * sin(x * 0.29 + ph * 1.7)
			if y >= dome_top and y <= hem:
				var c := "white"
				var fold := sin(x * 0.075 + ph) * 0.5 + 0.5
				if fold < 0.22:
					c = "g3"
				elif fold < 0.4:
					c = "cream"
				if dx > 0.55 or y > hem - 4:
					c = "g3" if c == "white" else "g2"
				if y > hem - 2:
					c = "g2"
				P(im, x, y, c)
	# estrelas roxas do forro
	for i in 22:
		var sx := lft + 8 + int(hsh(i, 1, 7) * (rgt - lft - 16))
		var sy := top + 10 + int(hsh(i, 2, 7) * (bot - top - 16))
		if im.get_pixel(sx, sy).a > 0.0 and im.get_pixel(sx, sy + 3).a > 0.0:
			for d in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				P(im, sx + d.x, sy + d.y, "p1")
			P(im, sx, sy, "p2")

func make_lencol() -> void:
	var fr := []
	# 0: subindo em arco da esquerda (pano ainda desenrolando)
	var a: Image = L.blank(SHEET_W, SHEET_H)
	sheet_shape(a, 20, 120, 10, 250, 6.0, 0.0)
	fr.append(ol(a))
	# 1: cúpula sobre o ringue inteiro (cobre os lutadores: topo y 204 na tela, barra no chão y 357)
	var b: Image = L.blank(SHEET_W, SHEET_H)
	sheet_shape(b, 20, SHEET_H - 7, 6, SHEET_W - 6, 2.0, 1.3)
	fr.append(ol(b))
	# 2: levantando (a barra sobe: os pés aparecem)
	var c: Image = L.blank(SHEET_W, SHEET_H)
	sheet_shape(c, 4, 116, 30, SHEET_W - 30, 7.0, 2.6)
	fr.append(ol(c))
	# 3: voando embora para a direita, pequeno, com brilho
	var d: Image = L.blank(SHEET_W, SHEET_H)
	sheet_shape(d, 6, 56, 300, 440, 5.0, 3.9)
	var dd := ol(d)
	for q in [[260, 60], [240, 90], [280, 100], [210, 70], [330, 80]]:
		for k in [Vector2i(0, 0), Vector2i(0, -2), Vector2i(0, 2), Vector2i(-2, 0), Vector2i(2, 0)]:
			P(dd, q[0] + k.x, q[1] + k.y, "y1" if k == Vector2i.ZERO else "p2")
	fr.append(dd)
	save_sheet("fx_world_sheet", "chave_mundial/fx_world_sheet.png", fr, 0.0,
		{"pos": [SHEET_POS.x, SHEET_POS.y], "z": 340, "anim": {"cobre": [0, 1], "levanta": [2, 3]},
		"note": "Fase 10a: o LENÇOL do Magno (moment.sheet). Desenhar em pos (canto de cima à esquerda), acima dos lutadores e das cordas (z 340) e abaixo do HUD. Ritmo sugerido: 0 (0,15 s) -> 1 (1,0 s: aqui troca a arena, ver arena_noite_mundial_swap) -> 2 (0,15 s) -> 3 (0,2 s) -> some. O lençol que SAI DA CARTOLA na mão dele é da pose de momento do Artista; este é o pano grande. Mesma semente, mesmo resultado."})

# ================================================================== 3. BUSTO DO CAPIVARÃO (Esconderijo)
## Mesma cabeça do mockup aprovado (ronda2a_capivarao_v2: HEAD_C2, cabeça de tijolo, olho de botão, remendo, costura),
## espelhada (olha para a esquerda, 3/4). Contexto novo: boné de entregador amarelo por cima da orelha, camisa listrada
## do Brejo F.C. MOLHADA DE SUOR (manchas), panfleto dobrado no bolso do calção. 5 quadros 64x64:
## 0 normal, 1 susto (o olho de verdade na fresta da boca), 2 bebendo (copo e canudo pela fresta da gola),
## 3 pensando (cabeça de lado, mão no focinho), 4 de costas (o ZÍPER emperrado na nuca da fantasia).
const HEAD_C2 := [
	"....kkk........................",
	"...kPPmk.......................",
	"...kPmmkkkkkkkkkkkkkkkk........",
	"...kmmmMMMMMMMgggggMMMMMMkk....",
	"..kmmmmmMMMMMMgGgGgMMMMMMMMkk..",
	".kmmmmmmmmMMMMgggggMMMMMMMMMMk.",
	".kmmmmdddmmmmmmmmmmmMMMMMMMNNMk",
	"kmmmmdDXDdmmmmmmmmmmmmmmmMMMMMk",
	"kmmmmdXDXdmmmmmmmmmmmmmmmmmmMMk",
	"kmmmmdDXDdmmmmmmmmmmmmmmmmmmmMk",
	"kmmmmmdddmmmmmmmmmmmmmmmmmmmmMk",
	"kmmXmmmmmmmmmmmmmmmmmmmmmmmmmmk",
	"kmmmXmmmmmmmmmmmmmmmmmmmmmmmmmk",
	"kmmmmXmmmmmmmmmmmmmmmmmmmmmmmmk",
	"kkmmmmXmmmmmmmmmmmmmmmmmmmmmmkk",
	".kmmmmmXmmmmmmmmmmmmkNNNNNNNYYk",
	".kkmmmmmXmmmmmmmmmmkNnNWeNnNYk.",
	"..kkmmmmmmmmmmmmmmmkNNnNnNNNNk.",
	"...kkkmmmmmmmmmmmmmmkkkkkkkkk..",
	".....kkkkmmmmmmmmmmmk..........",
	"........kkkkkkkkkkkk...........",
]
const HEAD_C2_LEG := {"k": "br1", "m": "br2", "M": "br3", "P": "sk1", "d": "d2", "D": "d1", "X": "cream",
	"g": "g1", "G": "cream", "N": "d1", "n": "g0", "W": "white", "e": "ink", "Y": "y0"}

func capi_head(eye: bool) -> Image:
	var rows: Array = HEAD_C2.duplicate()
	if not eye:
		rows[16] = (rows[16] as String).replace("We", "Nn")
	var im: Image = L.blank(31, 21)
	pmap(im, 0, 0, rows, HEAD_C2_LEG)
	var o: Image = L.outlined(im, "ink")
	o.flip_x()
	return o

func capi_cap(im: Image, x: int, y: int, back: bool) -> void:
	## boné de entregador amarelo por cima da orelha (aba para trás)
	var rows := [
		"...#######....",
		"..#yYYYYyy#...",
		".#yYYYYYyyy#..",
		".#yyYwwyyyy###",
		"#yyyyyyyyyybbb#",
		"###############",
	]
	if back:
		rows = [
			"..########..",
			".#yYYYYYyy#.",
			"#yYYYYYYyyy#",
			"#yyyyyyyyyy#",
			"#y#bbbbbb#y#",
			"############",
		]
	pmap(im, x, y, rows, {"#": "ink", "y": "y0", "Y": "y1", "w": "white", "b": "br2"})

func capi_torso(im: Image, back: bool) -> void:
	## ombros e tronco da camisa listrada (luz da esquerda), manchas de suor, calção com o panfleto
	var top := 25
	for y in range(top, 63):
		var t := float(y - top) / 38.0
		var hw := 15.0 + minf(t * 40.0, 8.0)
		if y < top + 4:
			hw = 10.0 + (y - top) * 3.2
		var xl := int(round(33 - hw))
		var xr := int(round(33 + hw))
		for x in range(xl, xr + 1):
			var c := "white"
			if (y - top) % 5 >= 3:
				c = "r1"
			var side := float(x - xl) / float(maxi(xr - xl, 1))
			if side > 0.72:
				c = "g3" if c == "white" else "r0"
			elif side > 0.6 and bayer(x, y) < (side - 0.6) * 8.0:
				c = "cream" if c == "white" else "r0"
			var s1 := Vector2((x - 30) / 6.0, (y - 40) / 5.0).length()
			var s2 := Vector2((x - 46) / 4.0, (y - 34) / 6.0).length()
			if (s1 < 1.0 or s2 < 1.0) and not back:
				c = "g3" if c in ["white", "cream"] else "r0"
			if y >= 56:
				c = "r1" if side < 0.7 else "r0"
				if y == 56:
					c = "cream"
			P(im, x, y, c)
		P(im, xl - 1, y, "ink")
		P(im, xr + 1, y, "ink")
	L.R(im, 9, 63, 48, 1, "ink")
	for x in range(22, 45):
		P(im, x, top - 1, "ink")
	L.R(im, 22, top, 22, 2, "r1")
	L.R(im, 22, top, 22, 1, "r2")
	if back:
		L.R(im, 25, 38, 17, 12, "white")
		L.text(im, "10", 27, 40, "r1", 1)
	else:
		pmap(im, 40, 53, ["#####.", "#cccc#", "#cgcc#", "#cccc#"], {"#": "ink", "c": "cream", "g": "g2"})

func capi_arm(im: Image, sx: int, sy: int, ex: int, ey: int, hx: int, hy: int) -> void:
	for seg in [[sx, sy, ex, ey], [ex, ey, hx, hy]]:
		for k in range(-3, 4):
			var c := "ink" if absi(k) == 3 else ("br2" if k < 1 else "br1")
			L.line(im, seg[0] + k, seg[1], seg[2] + k, seg[3], c)
	for seg in [[sx, sy, ex, ey], [ex, ey, hx, hy]]:
		for k in range(-2, 3):
			L.line(im, seg[0] + k, seg[1], seg[2] + k, seg[3], "br2" if k < 1 else "br1")
	L.ellipse(im, hx + 0.5, hy + 0.5, 3.5, 3.5, "ink")
	L.ellipse(im, hx + 0.5, hy + 0.5, 2.5, 2.5, "br1")
	L.ellipse(im, hx, hy, 1.5, 1.5, "br2")

func shear(src: Image, k: int) -> Image:
	## inclina a cabeça (de lado, pensando): cada 7 linhas desloca 1 px
	var w := src.get_width() + 6
	var o: Image = L.blank(w, src.get_height())
	for y in src.get_height():
		var dx := 3 + (y - src.get_height() / 2) * k / 7
		for x in src.get_width():
			var c := src.get_pixel(x, y)
			if c.a > 0.0:
				o.set_pixel(clampi(x + dx, 0, w - 1), y, c)
	return o

func capi_frame(kind: int) -> Image:
	var im: Image = L.blank(64, 64)
	var back := kind == 4
	capi_torso(im, back)
	if back:
		var h: Image = L.blank(30, 24)
		L.ellipse(h, 15, 12, 13.5, 11.5, "br2")
		L.ellipse(h, 12, 9, 8, 7, "br3")
		for e in [5, 24]:
			L.ellipse(h, e + 0.5, 3.5, 2.5, 2.5, "br1")
			P(h, e, 3, "sk1")
		for y in range(8, 23):
			P(h, 15, y, "g2" if y % 2 == 0 else "g3")
			P(h, 14, y, "br1")
			P(h, 16, y, "br1")
		pmap(h, 13, 13, ["###", "#Y#", "#Y#", "#Y#", ".#."], {"#": "ink", "Y": "y1"})
		var ho: Image = L.outlined(h, "ink")
		blit(im, ho, 17, 2)
		capi_cap(im, 21, 0, true)
		capi_arm(im, 14, 30, 11, 46, 12, 55)
		capi_arm(im, 52, 30, 55, 46, 54, 55)
		return im
	var head := capi_head(kind == 1)
	var hx := 11
	var hy := 4 if kind != 1 else 2
	if kind == 3:
		head = shear(head, 1)
		hx -= 3
	if kind == 2:
		capi_arm(im, 16, 30, 11, 46, 14, 39)
	elif kind == 3:
		capi_arm(im, 16, 30, 8, 42, 10, 25)
	else:
		capi_arm(im, 16, 30, 12, 46, 13, 55)
	capi_arm(im, 50, 30, 54, 46, 53, 55)
	blit(im, head, hx, hy)
	capi_cap(im, hx + 17, hy - 3, false)
	if kind == 3:
		L.ellipse(im, 10.5, 25.5, 3.5, 3.5, "ink")
		L.ellipse(im, 10.5, 25.5, 2.5, 2.5, "br1")
		L.ellipse(im, 10, 25, 1.5, 1.5, "br2")
	if kind == 2:
		L.R(im, 9, 34, 9, 11, "ink")
		L.R(im, 10, 35, 7, 9, "g3")
		L.R(im, 10, 37, 7, 6, "b3")
		L.R(im, 10, 35, 1, 9, "white")
		L.ellipse(im, 15.5, 40.5, 2.5, 2.5, "ink")
		L.ellipse(im, 15.5, 40.5, 1.5, 1.5, "br2")
		for i in 12:
			var p := Vector2(14, 34).lerp(Vector2(19, 22), float(i) / 11.0)
			P(im, int(p.x) + 1, int(p.y), "ink")
			P(im, int(p.x), int(p.y), "r2" if i % 3 else "white")
	if kind == 1:
		for q in [[6, 4], [4, 8], [46, 0]]:
			P(im, q[0], q[1], "white")
			P(im, q[0], q[1] + 1, "b3")
	return im

func make_capivarao() -> void:
	var fr := []
	for k in 5:
		fr.append(capi_frame(k))
	save_sheet("capivarao_bust", "chave_mundial/capivarao_bust.png", fr, 0.0,
		{"anim": {"normal": [0], "susto": [1], "bebendo": [2], "pensando": [3], "costas": [4]},
		"note": "Fase 10a: BUSTO DO CAPIVARÃO no canto do Esconderijo (64x64, fundo transparente; por cima de capivarao_bust_frame em +4,+4). Cabeça do mockup aprovado (ronda2a_capivarao_v2) olhando para a esquerda; boné de entregador, camisa molhada de suor, panfleto no bolso do calção. Sugestão: normal parado; susto na 1ª fala (capi_first) e na derrota (capi_loss); bebendo no quadro vazio (capi_empty) e na vitória 2 (capi_win_2); pensando ao dar pista; costas quando sai (1 toque pula). Sem animação de luta."})
	var fm: Image = L.blank(72, 72)
	L.R(fm, 0, 0, 72, 72, "ink")
	L.R(fm, 1, 1, 70, 70, "br1")
	L.R(fm, 1, 1, 70, 1, "br2")
	L.R(fm, 3, 3, 66, 66, "ink")
	for y in range(4, 68):
		for x in range(4, 68):
			var c := "br2"
			var h := hsh(x, y, 23)
			if h < 0.18:
				c = "br3"
			elif h < 0.3:
				c = "br1"
			P(fm, x, y, c)
	L.ellipse(fm, 36, 6, 2.5, 2.5, "ink")
	L.ellipse(fm, 36, 6, 1.5, 1.5, "r2")
	P(fm, 35, 5, "r3")
	save_sheet("capivarao_bust_frame", "chave_mundial/capivarao_bust_frame.png", [fm], 0.0,
		{"note": "Fase 10a: retalho de cortiça com a tachinha atrás do busto (72x72; o busto vai em +4,+4). Opcional."})

# ================================================================== 4. PÁGINAS DE QUADRINHO (álbum do Esconderijo)
## 176x232, papel de jornal amarelado, caneta esferográfica azul, traço desigual de gente comum (linhas com tremido),
## canto dobrado, mancha de café ou dobra diferente em cada uma, carimbo do Esconderijo (gato) e um rabisco de
## assinatura. Título escrito à mão em cima (título, desenhista e legenda completos a UI escreve fora da página).
## Versão RARA (desafio cumprido): o desenhista voltou e coloriu com canetinha (fora da linha 1 px, como gente faz),
## mais detalhe, e o SELO DOURADO DO GATO no canto.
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

const P1 := Rect2i(8, 24, 78, 76)
const P2 := Rect2i(90, 24, 78, 76)
const P3 := Rect2i(8, 104, 160, 102)

# ---------------------------------------------------------------- página do Magno (vendedor de espetinho)
func page_w1(rare: bool) -> Image:
	_seed = 100
	var im := pg_paper(71, "tr")
	coffee(im, 142, 190, 13.0)
	hand_text(im, "O COELHO NA PLATEIA", 84, 9)
	pen(im, Vector2(26, 19), Vector2(142, 19), "b2", 0.5)
	# --- quadro 1: o mágico rodando a capa
	if rare:
		marker(im, P1, func(x, y): return Vector2((x - 54) / 22.0, (y - 64) / 20.0).length() < 1.0 and x > 42 and P1.has_point(Vector2i(x, y)), "p1")
		marker(im, P1, rect_in(Rect2i(36, 39, 10, 3)), "p2", Vector2i.ZERO)
	pen_oval(im, 40, 49, 4, 5)
	pen_poly(im, [Vector2(35, 44), Vector2(35, 32), Vector2(45, 32), Vector2(45, 44)])
	pen(im, Vector2(31, 44), Vector2(49, 44))
	hatch(im, Rect2i(36, 33, 9, 6), rect_in(Rect2i(36, 33, 9, 6)), "b1", 2)
	pen(im, Vector2(40, 54), Vector2(40, 76))
	pen(im, Vector2(40, 76), Vector2(34, 94))
	pen(im, Vector2(40, 76), Vector2(46, 94))
	pen(im, Vector2(40, 59), Vector2(29, 49))
	pen(im, Vector2(40, 59), Vector2(52, 46))
	pen_oval(im, 54, 64, 22, 20, "b1", 0.6, -2.2, 1.6)
	pen(im, Vector2(52, 46), Vector2(41, 82))
	for s in [[60, 56], [66, 70], [56, 76], [70, 58]]:
		pen(im, Vector2(s[0] - 2, s[1]), Vector2(s[0] + 2, s[1]), "b1", 0.1)
		pen(im, Vector2(s[0], s[1] - 2), Vector2(s[0], s[1] + 2), "b1", 0.1)
		if rare:
			P(im, s[0], s[1], "y0")
	for k in 3:
		pen(im, Vector2(77, 50 + k * 6), Vector2(82, 52 + k * 6), "b2", 0.2)
	pen(im, Vector2(12, 95), Vector2(82, 95), "b2", 0.8)
	panel_box(im, P1)
	# --- quadro 2: a cartola tremendo
	if rare:
		marker(im, P2, rect_in(Rect2i(117, 41, 25, 24)), "d2")
		marker(im, P2, rect_in(Rect2i(117, 65, 25, 5)), "p1")
	pen_poly(im, [Vector2(116, 72), Vector2(116, 40), Vector2(142, 40), Vector2(142, 72)])
	pen(im, Vector2(108, 72), Vector2(150, 72))
	pen_oval(im, 129, 73, 21, 3, "b1", 0.3, 0.0, PI)
	pen(im, Vector2(116, 65), Vector2(142, 65), "b1", 0.3)
	hatch(im, Rect2i(117, 41, 25, 24), rect_in(Rect2i(117, 41, 25, 24)), "b2", 3, -1)
	for s in [-1, 1]:
		for k in 2:
			var bx: float = 129 + s * (19 + k * 5)
			pen_oval(im, bx - s * 5, 56, 4, 7 + k * 3, "b1", 0.2, -0.9 if s > 0 else PI - 0.9, 0.9 if s > 0 else PI + 0.9)
	hand_text(im, "TREME TREME", 129, 84)
	pen(im, Vector2(152, 30), Vector2(153, 37))
	P(im, 153, 40, "b1")
	panel_box(im, P2)
	# --- quadro 3: o COELHO grande demais (as orelhas furam a borda), o vulto só uma sombra no canto
	if rare:
		marker(im, P3, func(x, y): return ell_in(88, 166, 40, 34).call(x, y) and y < 205, "g2")
		marker(im, P3, ell_in(88, 130, 26, 21), "g2")
		marker(im, P3, func(x, y): return ell_in(88, 176, 22, 18).call(x, y) and y < 205, "white", Vector2i.ZERO)
		marker(im, Rect2i(50, 88, 80, 30), func(x, y): return (Vector2(x, y) - Vector2(62, 104)).length() < 5.0 or (Vector2(x, y) - Vector2(114, 104)).length() < 5.0, "g2")
	pen_oval(im, 88, 166, 40, 34, "b1", 0.5, -PI, 0.0)
	pen(im, Vector2(48, 166), Vector2(48, 205))
	pen(im, Vector2(128, 166), Vector2(128, 205))
	pen_oval(im, 88, 130, 26, 21)
	pen_poly(im, [Vector2(72, 112), Vector2(66, 96), Vector2(58, 90), Vector2(52, 102), Vector2(56, 130)])
	pen_poly(im, [Vector2(104, 112), Vector2(110, 96), Vector2(118, 90), Vector2(124, 102), Vector2(120, 130)])
	pen(im, Vector2(75, 125), Vector2(84, 125))
	pen(im, Vector2(92, 125), Vector2(101, 125))
	pen_oval(im, 80, 128, 3, 2, "b1", 0.1, 0.0, PI)
	pen_oval(im, 96, 128, 3, 2, "b1", 0.1, 0.0, PI)
	P(im, 80, 128, "b1")
	P(im, 96, 128, "b1")
	pen_oval(im, 88, 136, 3, 2, "b1", 0.1)
	pen_poly(im, [Vector2(86, 140), Vector2(86, 143), Vector2(90, 143), Vector2(90, 140)])
	for s in [-1, 1]:
		for k in 3:
			pen(im, Vector2(88 + s * 6, 137 + k), Vector2(88 + s * 20, 134 + k * 3), "b2", 0.2)
	pen_poly(im, [Vector2(56, 160), Vector2(110, 172), Vector2(118, 166)])
	pen_poly(im, [Vector2(120, 158), Vector2(66, 174), Vector2(58, 168)])
	# o vulto: só uma sombra pequena com orelhinhas de capuz
	for y in range(186, 204):
		for x in range(15, 31):
			if Vector2((x - 23) / 6.0, (y - 196) / 8.5).length() < 1.0 and posmod(x + y, 2) == 0:
				P(im, x, y, "b1")
	pen(im, Vector2(19, 189), Vector2(19, 185))
	pen(im, Vector2(27, 189), Vector2(27, 185))
	pen(im, Vector2(31, 184), Vector2(42, 176), "b2", 0.3)
	hand_text(im, "VULTO?", 26, 168, "b2")
	# a barraquinha de espetinho do desenhista (ele se desenhou), com fumaça
	pen_poly(im, [Vector2(134, 204), Vector2(134, 190), Vector2(164, 190), Vector2(164, 204)])
	for k in 4:
		pen(im, Vector2(137 + k * 7, 188), Vector2(141 + k * 7, 178), "b1", 0.2)
		pen_oval(im, 139 + k * 7, 183, 2, 2, "b1", 0.1)
	pen_oval(im, 150, 170, 4, 3, "b2", 0.3, PI, TAU)
	pen_oval(im, 154, 163, 3, 3, "b2", 0.3, PI, TAU)
	if rare:
		for k in 4:
			P(im, 139 + k * 7, 183, "br2")
		marker(im, P3, rect_in(Rect2i(135, 191, 29, 13)), "r2", Vector2i(1, 0))
		pen_poly(im, [Vector2(82, 150), Vector2(94, 156), Vector2(94, 150), Vector2(82, 156)], "p0", true, 0.1)
		for k in 7:
			pen_oval(im, 16 + k * 5, 112 + (k % 2) * 3, 2, 2, "b2", 0.1)
	panel_box(im, P3)
	esconderijo_stamp(im, 158, 219)
	signature(im, 12, 214)
	if rare:
		gold_seal(im, 22, 26)
	return im

# ---------------------------------------------------------------- página do Nonato (Dona Gilda, 4º andar)
func page_w2(rare: bool) -> Image:
	_seed = 300
	var im := pg_paper(93, "bl")
	hand_text(im, "O GINÁSIO QUE NINGUÉM", 88, 3)
	hand_text(im, "MOSTRA NO MAPA", 88, 12)
	# --- quadro 1: as luzes do telhado acendendo, numeradas
	pen(im, Vector2(10, 34), Vector2(84, 34))
	for k in 4:
		var lx := 18 + k * 18
		if rare and (k < 3 or true):
			marker(im, P1, func(x, y): return y > 48 and y < 90 and absf(x - lx) < 2.0 + (y - 48) * 0.18, "y2", Vector2i.ZERO)
		pen(im, Vector2(lx, 34), Vector2(lx, 42), "b1", 0.1)
		pen_poly(im, [Vector2(lx - 5, 47), Vector2(lx - 2, 42), Vector2(lx + 2, 42), Vector2(lx + 5, 47)], "b1", true, 0.2)
		if rare:
			P(im, lx, 46, "y1")
		if k < 3 or rare:
			for r in [-1, 0, 1]:
				pen(im, Vector2(lx + r * 3, 50), Vector2(lx + r * 7, 58), "b2", 0.2)
		L.text(im, str(k + 1), lx - 2, 64, "b1", 1)
	pen(im, Vector2(12, 92), Vector2(82, 92), "b2", 0.6)
	panel_box(im, P1)
	# --- quadro 2: cadeiras vazias aplaudindo
	for k in 4:
		var cx := 96 + k * 17
		if rare:
			marker(im, P2, rect_in(Rect2i(cx + 1, 55, 10, 7)), "br3", Vector2i.ZERO)
		pen_poly(im, [Vector2(cx, 84), Vector2(cx, 54), Vector2(cx + 11, 54), Vector2(cx + 11, 84)], "b1", false, 0.3)
		pen(im, Vector2(cx, 62), Vector2(cx + 11, 62), "b1", 0.2)
		if k % 2 == 0:
			pen(im, Vector2(cx + 1, 74), Vector2(cx + 12, 74), "b1", 0.2)
			pen(im, Vector2(cx + 1, 77), Vector2(cx + 12, 77), "b1", 0.2)
		else:
			pen(im, Vector2(cx + 2, 64), Vector2(cx + 2, 76), "b1", 0.2)
			pen_oval(im, cx + 6, 70, 6, 6, "b2", 0.2, -2.2, -0.9)
	hand_text(im, "PLÁ PLÁ", 129, 38)
	hand_text(im, "PLÁ!", 152, 90, "b2")
	panel_box(im, P2)
	# --- quadro 3: o ginásio INTEIRO POR FORA (o erro), com a janelinha dos dois se cumprimentando
	if rare:
		marker(im, P3, rect_in(Rect2i(36, 141, 104, 59)), "br3")
		marker(im, P3, rect_in(Rect2i(55, 125, 67, 8)), "r2")
	pen_oval(im, 150, 118, 6, 6, "b1", 0.2)
	for s in [[20, 116], [36, 122], [130, 112], [158, 136], [24, 140]]:
		pen(im, Vector2(s[0] - 1, s[1]), Vector2(s[0] + 1, s[1]), "b2", 0.0)
	pen_poly(im, [Vector2(36, 200), Vector2(36, 140), Vector2(140, 140), Vector2(140, 200)])
	pen_oval(im, 88, 140, 52, 18, "b1", 0.4, PI, TAU)
	pen_poly(im, [Vector2(54, 124), Vector2(122, 124), Vector2(122, 133), Vector2(54, 133)], "b1", true, 0.3)
	L.text(im, "RUA 9", 74, 126, "b1", 1)
	hand_text(im, "1961", 88, 143)
	for k in 4:
		var wx := 42 + k * 24
		if rare:
			marker(im, P3, rect_in(Rect2i(wx + 1, 155, 11, 13)), "y1", Vector2i.ZERO)
		else:
			hatch(im, Rect2i(wx + 1, 155, 11, 13), rect_in(Rect2i(wx + 1, 155, 11, 13)), "b2", 3)
		pen_poly(im, [Vector2(wx, 154), Vector2(wx + 12, 154), Vector2(wx + 12, 168), Vector2(wx, 168)], "b1", true, 0.2)
	pen_poly(im, [Vector2(78, 200), Vector2(78, 178), Vector2(94, 178), Vector2(94, 200)])
	if rare:
		marker(im, P3, rect_in(Rect2i(105, 177, 25, 17)), "b3", Vector2i.ZERO)
	pen_poly(im, [Vector2(104, 176), Vector2(130, 176), Vector2(130, 194), Vector2(104, 194)], "b1", true, 0.2)
	for s in [0, 1]:
		var fx: int = 111 + s * 11
		pen_oval(im, fx, 181, 2, 2, "b1", 0.1)
		pen(im, Vector2(fx, 183), Vector2(fx, 189), "b1", 0.1)
		pen(im, Vector2(fx, 189), Vector2(fx - 2, 193), "b1", 0.1)
		pen(im, Vector2(fx, 189), Vector2(fx + 2, 193), "b1", 0.1)
	pen(im, Vector2(112, 185), Vector2(121, 185), "b1", 0.1)
	pen(im, Vector2(150, 162), Vector2(134, 180), "b1", 0.3)
	pen(im, Vector2(134, 180), Vector2(139, 179), "b1", 0.1)
	pen(im, Vector2(134, 180), Vector2(135, 175), "b1", 0.1)
	hand_text(im, "AQUI!", 154, 152)
	pen(im, Vector2(12, 202), Vector2(164, 202), "b2", 0.8)
	if rare:
		for k in 7:
			pen_poly(im, [Vector2(46 + k * 13, 135), Vector2(49 + k * 13, 139), Vector2(52 + k * 13, 135)], ["r2", "b2", "y0"][k % 3], true, 0.1)
		for q in [[108, 175], [127, 175], [117, 173]]:
			P(im, q[0], q[1], "b3")
	panel_box(im, P3)
	crease(im, 116)
	esconderijo_stamp(im, 156, 219)
	signature(im, 24, 214)
	if rare:
		gold_seal(im, 154, 26)
	return im

func page_cover() -> Image:
	## capa: pasta de papelão pardo, lombada com furos, elástico, cantoneiras, gato grande carimbado, globo carimbado
	## torto, mancha de café, e a etiqueta creme EM BRANCO (a UI escreve comic_world_cover_title nela)
	var im: Image = L.blank(PW, PH)
	L.R(im, 0, 0, PW, PH, "ink")
	for y in range(1, PH - 1):
		for x in range(1, PW - 1):
			var c := "br2"
			var h := hsh(x, y / 2, 77)
			if h < 0.12:
				c = "br1"
			elif h > 0.9:
				c = "br3"
			if x < 14:
				c = "br1" if x != 13 else "ink"
			P(im, x, y, c)
	for k in 3:
		L.ellipse(im, 7, 50 + k * 66, 2.5, 2.5, "ink")
		P(im, 6, 49 + k * 66, "g2")
	for cn in [[1, 1, 1, 1], [PW - 2, 1, -1, 1], [1, PH - 2, 1, -1], [PW - 2, PH - 2, -1, -1]]:
		for j in 10:
			for i in 10 - j:
				P(im, cn[0] + i * cn[2], cn[1] + j * cn[3], "d1")
	L.R(im, 26, 28, 132, 30, "ink")
	L.R(im, 27, 29, 130, 28, "cream")
	for x in range(28, 156):
		if hsh(x, 3, 5) < 0.06:
			P(im, x, 30 + int(hsh(x, 4, 5) * 25), "g3")
	L.R(im, 80, 24, 26, 8, "y2")
	L.R(im, 80, 31, 26, 1, "g3")
	var cat := [
		"......#........#......",
		"......##......##......",
		"......####..####......",
		"......##########......",
		".....############.....",
		".....############.....",
		"......##########......",
		".......########.......",
		"......##########......",
		".....############.....",
		"....##############....",
		"....##############....",
		"...################...",
		"...################...",
		"...################...",
		"...################.##",
		"...################.##",
		"....##############.##.",
		".....############.##..",
		"......##########.##...",
		".......##############.",
		"........###########...",
	]
	for j in cat.size():
		for i in (cat[j] as String).length():
			if cat[j][i] == "#":
				for dy in 2:
					for dx in 2:
						var x := 62 + i * 2 + dx
						var y := 84 + j * 2 + dy
						if hsh(x, y, 9) < 0.9:
							P(im, x, y, "ink")
	L.ring(im, 138.5, 186.5, 14, 14, 1.0, "r1")
	L.ring(im, 138.5, 186.5, 7, 14, 1.0, "r1")
	L.R(im, 125, 186, 28, 1, "r1")
	for y in range(171, 202):
		for x in range(123, 155):
			if hsh(x, y, 13) < 0.3 and im.get_pixel(x, y) == L.C.r1:
				P(im, x, y, "br2")
	coffee(im, 44, 192, 12.0)
	L.R(im, PW - 20, 1, 4, PH - 2, "ink")
	L.R(im, PW - 19, 1, 2, PH - 2, "d2")
	return im

func page_missing() -> Image:
	var im: Image = L.blank(PW, PH)
	L.R(im, 0, 0, PW, PH, "d1")
	for x in PW:
		for y in [0, PH - 1]:
			if (x / 4) % 2 == 0:
				P(im, x, y, "g0")
	for y in PH:
		for x in [0, PW - 1]:
			if (y / 4) % 2 == 0:
				P(im, x, y, "g0")
	for y in range(4, PH - 4):
		for x in range(4, PW - 4):
			if bayer(x, y) > 0.94:
				P(im, x, y, "d2")
	L.text_center(im, "???", PW / 2, PH / 2 - 7, "g2", 2)
	return im

func make_comics() -> void:
	var common := "176x232. Desenhar a 1x (ou 2x inteiro) no álbum; título, desenhista e legenda completos [ROT] a UI escreve fora da página (na página só o título à mão, o rabisco de assinatura e o carimbo do Esconderijo)."
	save_sheet("comic_world_cover", "chave_mundial/comic/comic_world_cover.png", [page_cover()], 0.0,
		{"label_rect": [27, 29, 130, 28], "note": "Fase 10a: CAPA DO ÁLBUM (comic.cover): pasta de papelão pardo, lombada com furos, elástico, cantoneiras, gato grande carimbado, globo carimbado torto, mancha de café. A etiqueta creme em label_rect fica EM BRANCO: a UI escreve comic_world_cover_title nela, texto escuro. " + common})
	save_sheet("comic_w1", "chave_mundial/comic/comic_w1.png", [page_w1(false)], 0.0,
		{"note": "Fase 10a: página do MAGNO, 'O COELHO NA PLATEIA' (vendedor de espetinho). 1) o mágico rodando a capa; 2) a cartola tremendo, TREME TREME; 3) o COELHO grande demais, as orelhas furam a borda do quadro (o erro), o vulto é só uma sombra no canto com 'VULTO?', e o desenhista se desenhou com a barraquinha de espetinho. Canto de cima dobrado, mancha de café. " + common})
	save_sheet("comic_w1_rare", "chave_mundial/comic/comic_w1_rare.png", [page_w1(true)], 0.0,
		{"note": "Fase 10a: VERSÃO RARA do Magno (desafio cumprido): canetinha fora da linha (capa roxa, coelho cinza, barraquinha vermelha), gravatinha no coelho, plateia de pontinhos, estrelas amarelas, SELO DOURADO DO GATO no canto. " + common})
	save_sheet("comic_w2", "chave_mundial/comic/comic_w2.png", [page_w2(false)], 0.0,
		{"note": "Fase 10a: página do NONATO, 'O GINÁSIO QUE NINGUÉM MOSTRA NO MAPA' (Dona Gilda). 1) as luzes do telhado acendendo, numeradas 1 2 3 4 (a 4ª ainda sem raio); 2) cadeiras vazias aplaudindo, PLÁ PLÁ; 3) ela desenhou o ginásio INTEIRO POR FORA (o erro), com RUA 9 e 1961 na fachada, a janelinha com os dois se cumprimentando e a seta AQUI!. Dobra no meio, canto de baixo dobrado. " + common})
	save_sheet("comic_w2_rare", "chave_mundial/comic/comic_w2_rare.png", [page_w2(true)], 0.0,
		{"note": "Fase 10a: VERSÃO RARA do Nonato: canetinha (fachada, faixa, janelas amarelas, a 4ª luz acesa também, brilho frio na janelinha), bandeirinhas no telhado, SELO DOURADO DO GATO. " + common})
	save_sheet("comic_page_missing", "chave_mundial/comic/comic_page_missing.png", [page_missing()], 0.0,
		{"note": "Fase 10a: PÁGINA QUE FALTA (vilão ainda não vencido e as vagas da 10b/10c): moldura tracejada vazia com ??? [ROT comic_locked], sem dica do conteúdo."})

# ================================================================== 5. ÍCONES (16x16 e 9x9, contorno ink, luz de cima/esquerda)
func icon_globe(sz: int) -> Image:
	## CHAVE MUNDIAL: o globo com as orelhas do gato preto
	var im: Image = L.blank(sz, sz)
	var big := sz >= 16
	var c := Vector2(sz / 2.0, sz / 2.0 + (1.0 if big else 0.5))
	var r := 6.0 if big else 3.4
	for y in sz:
		for x in sz:
			var v := Vector2(x + 0.5, y + 0.5) - c
			if v.length() <= r:
				var col := "b1"
				if v.x + v.y < -r * 0.5:
					col = "b2"
				var land := hsh(x / 2, y / 2, 3) < 0.4 if big else ((x + y) % 3 == 0)
				if land:
					col = "gr2" if v.x + v.y < 0 else "gr1"
				P(im, x, y, col)
	var ears := [[3, 1], [11, 1]] if big else [[1, 0], [6, 0]]
	for e in ears:
		if big:
			pmap(im, e[0], e[1], ["#...", "##..", "###."], {"#": "d1"})
			pmap(im, e[0] + 2 - (0 if e[0] < 8 else 2), e[1], [] , {})
		else:
			P(im, e[0], e[1], "d1")
			P(im, e[0], e[1] + 1, "d1")
			P(im, e[0] + 1, e[1] + 1, "d1")
	if big:
		# orelha direita espelhada
		for y in 3:
			for x in 4:
				im.set_pixel(11 + x, 1 + y, Color(0, 0, 0, 0))
		pmap(im, 11, 1, ["...#", "..##", ".###"], {"#": "d1"})
		P(im, 5, 6, "white")
	return ol(im)

func icon_clue(sz: int, empty: bool) -> Image:
	## PISTA DO CAPIVARÃO: o panfleto dobrado (ele entrega panfleto) com o carimbinho da cabeça de capivara
	var im: Image = L.blank(sz, sz)
	if sz >= 16:
		var r := Rect2i(3, 1, 10, 14)
		if empty:
			for y in range(r.position.y, r.end.y):
				for x in range(r.position.x, r.end.x):
					var edge := x == r.position.x or x == r.end.x - 1 or y == r.position.y or y == r.end.y - 1
					if edge and (x + y) % 2 == 0:
						P(im, x, y, "g1")
			return im
		L.R(im, r.position.x, r.position.y, r.size.x, r.size.y, "cream")
		L.R(im, r.position.x, r.position.y, 1, r.size.y, "white")
		L.R(im, 3, 8, 10, 1, "g3")                       # dobra
		for k in 2:
			L.R(im, 5, 10 + k * 2, 6, 1, "g2")
		pmap(im, 5, 2, [".mmmm.", "mmmmMM", "mdmmmM", ".mmmm."], {"m": "br2", "M": "br3", "d": "ink"})
		pmap(im, 9, 1, ["...", "..."], {})
		P(im, 12, 1, "g3")
		return ol(im)
	var r9 := Rect2i(2, 1, 5, 7)
	if empty:
		for y in range(1, 8):
			for x in range(2, 7):
				if (x == 2 or x == 6 or y == 1 or y == 7) and (x + y) % 2 == 0:
					P(im, x, y, "g1")
		return im
	L.R(im, r9.position.x, r9.position.y, r9.size.x, r9.size.y, "cream")
	L.R(im, 3, 2, 3, 2, "br2")
	P(im, 3, 2, "ink")
	L.R(im, 3, 5, 3, 1, "g2")
	return ol(im)

func icon_hat(sz: int) -> Image:
	## adv_sumico: a cartola com a fumacinha (SUMIU!)
	var im: Image = L.blank(sz, sz)
	if sz >= 16:
		pmap(im, 0, 0, [
			"................",
			"....########....",
			"....#kkkkLL#....",
			"....#kkkkkL#....",
			"....#kkkkkL#....",
			"....#kkkkkL#....",
			"....#ppyppp#....",
			"....#pppppp#....",
			"..############..",
			"..#kkkkkkkkLL#..",
			"..############..",
			"...........##...",
			".........##GG#..",
			"........#GGGGg#.",
			"........#gGGgg#.",
			".........#####..",
		], {"#": "ink", "k": "d1", "L": "d2", "p": "p1", "y": "y1", "G": "g3", "g": "g2"})
	else:
		pmap(im, 0, 0, [
			"..#####..",
			"..#kkL#..",
			"..#kkL#..",
			"..#pyp#..",
			"#######..",
			"#kkkkL#..",
			"#######G.",
			".....#GG#",
			"......##.",
		], {"#": "ink", "k": "d1", "L": "d2", "p": "p1", "y": "y1", "G": "g3"})
	return im

func icon_glove(sz: int, ghost: bool) -> Image:
	## adv_brilho: a luva de tira do Nonato. Fantasma = azul pálido com halo e brilho; _open = couro sólido (o brilho apagou)
	var im: Image = L.blank(sz, sz)
	var k := float(sz) / 16.0
	var fill := func(x: int, y: int) -> String:
		var v := Vector2(x + 0.5, y + 0.5) / k
		var body := Vector2((v.x - 8.5) / 5.0, (v.y - 6.5) / 4.8).length() <= 1.0
		var thumb := Vector2((v.x - 4.0) / 2.2, (v.y - 9.5) / 2.4).length() <= 1.0
		var cuff := v.x >= 5.0 and v.x <= 12.0 and v.y >= 10.0 and v.y <= 14.0
		if cuff:
			return "cuff"
		if body or thumb:
			return "body"
		return ""
	for y in sz:
		for x in sz:
			var part: String = fill.call(x, y)
			if part == "":
				continue
			var lit := x + y < sz * 0.8
			if ghost:
				P(im, x, y, ("white" if (lit and (x + y) % 3 == 0) else "b3") if part == "body" else ("st3" if (x + y) % 2 == 0 else "b3"))
			else:
				P(im, x, y, ("br3" if lit else "br2") if part == "body" else ("cream" if y % 2 == 0 else "g3"))
	var o := ol(im, "b2" if ghost else "ink")
	if ghost and sz >= 16:
		for y in sz:
			for x in sz:
				if o.get_pixel(x, y).a == 0.0:
					var near := false
					for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
						var q: Vector2i = Vector2i(x, y) + d
						if q.x >= 0 and q.y >= 0 and q.x < sz and q.y < sz and o.get_pixel(q.x, q.y) == L.C.b2:
							near = true
					if near and (x + y) % 2 == 0:
						P(o, x, y, "b1")
		P(o, 13, 1, "white")
		P(o, 13, 0, "b3")
		P(o, 12, 1, "b3")
		P(o, 14, 1, "b3")
		P(o, 13, 2, "b3")
	elif not ghost and sz >= 16:
		P(o, 14, 3, "g1")
		P(o, 15, 6, "g1")
	return o

func icon_style(kind: String) -> Image:
	var im: Image = L.blank(16, 16)
	if kind == "cartola":
		# faixa roxa com a estrela, nó e pontas
		for x in range(1, 13):
			var dy := 1 if x in [1, 2, 11, 12] else 0
			P(im, x, 3 + dy, "p2")
			P(im, x, 4 + dy, "p1")
			P(im, x, 5 + dy, "p1")
			P(im, x, 6 + dy, "p0")
		pmap(im, 12, 3, ["pp.", "pPp", ".pp", ".pp", "..p", "..p"], {"p": "p1", "P": "p2"})
		pmap(im, 6, 3, [".y.", "yyy", ".y."], {"y": "y1"})
	else:
		# calção 1961: creme antigo com a listra azul-marinho e o cós
		pmap(im, 2, 2, [
			"bbbbbbbbbbbb",
			"cccccccccccg",
			"cWcccccccccg",
			"cWcccccccccg",
			"cWccccc.cccg",
			"cWcccc...ccg",
			"cWccc.....cg",
			"bWccc.....cb",
		], {"b": "b1", "c": "cream", "W": "white", "g": "g3"})
	var o := ol(im)
	cat_stamp(o, 0, 11, "y1")
	return o

func icon_album(sz: int) -> Image:
	## o ÁLBUM do Esconderijo: pasta parda com o gato preto e o elástico
	var im: Image = L.blank(sz, sz)
	if sz >= 16:
		pmap(im, 1, 1, [
			"Bmmmmmmmmmmmme",
			"BmMMMMMMMMMMme",
			"BmMMkMMMMkMMme",
			"BmMMkkMMkkMMme",
			"BmMMkkkkkkMMme",
			"BmMMkykkykMMme",
			"BmMMkkkkkkMMme",
			"BmMMMkkkkMMMme",
			"BmMMMMMMMMMMme",
			"BmMMMMMMMMMMme",
			"BmmmmmmmmmmmMe",
			"Bccccccccccccc",
		], {"B": "br1", "m": "br2", "M": "br3", "k": "ink", "y": "y1", "e": "d2", "c": "cream"})
		for y in range(1, 13):
			P(im, 1, y, "br0")
	else:
		pmap(im, 1, 1, ["Bmmmme", "BmkkMe", "BmkkMe", "BmMMMe", "Bmmmme", "Bccccc"], {"B": "br1", "m": "br2", "M": "br3", "k": "ink", "e": "d2", "c": "cream"})
	return ol(im)

func make_icons() -> void:
	save_sheet("icon_world_key", "ui/icon_world_key.png", [icon_globe(16)], 0.0,
		{"note": "Fase 10a: ícone da CHAVE MUNDIAL 16x16 (o globo com as orelhas do gato preto): cartão da noite no Esconderijo, prévia, Dossiê (bloco CHAVE MUNDIAL)."})
	save_sheet("icon_world_key_9", "ui/icon_world_key_9.png", [icon_globe(9)], 0.0, {"note": "Fase 10a: o mesmo em 9x9 (linhas de texto, dica 'SÓ NO COMPLEXO E NO TEMPLO')."})
	save_sheet("icon_world_clue", "ui/icon_world_clue.png", [icon_clue(16, false)], 0.0,
		{"note": "Fase 10a: PISTA DO CAPIVARÃO 16x16: o panfleto dobrado (ele faz bico de entregador) com o carimbinho da cabeça de capivara. Na prévia 'PISTA DO CAPIVARÃO: n/2' desenhar 2 vagas: icon_world_clue para cada pista ganha e icon_world_clue_empty para a que falta."})
	save_sheet("icon_world_clue_empty", "ui/icon_world_clue_empty.png", [icon_clue(16, true)], 0.0, {"note": "Fase 10a: vaga de pista ainda não ganha (tracejado cinza), 16x16."})
	save_sheet("icon_world_clue_9", "ui/icon_world_clue_9.png", [icon_clue(9, false)], 0.0, {"note": "Fase 10a: pista 9x9."})
	save_sheet("icon_world_clue_empty_9", "ui/icon_world_clue_empty_9.png", [icon_clue(9, true)], 0.0, {"note": "Fase 10a: vaga de pista 9x9."})
	save_sheet("adv_sumico", "ui/adv_sumico.png", [icon_hat(16)], 0.0,
		{"note": "Fase 10a: passiva adv_sumico (SOME E VOLTA) 16x16: a cartola com a fumacinha. É também o ícone do sinal SUMIU! [ROT world_sumiu] na luta, como os outros adv_*."})
	save_sheet("adv_sumico_9", "ui/adv_sumico_9.png", [icon_hat(9)], 0.0, {"note": "Fase 10a: adv_sumico 9x9."})
	save_sheet("adv_brilho", "ui/adv_brilho.png", [icon_glove(16, true)], 0.0,
		{"note": "Fase 10a: passiva adv_brilho (BRILHO) 16x16: a luva de tira do Nonato translúcida, com o halo frio e o brilho. Sinal ATRAVESSOU [ROT world_atravessou]."})
	save_sheet("adv_brilho_9", "ui/adv_brilho_9.png", [icon_glove(9, true)], 0.0, {"note": "Fase 10a: adv_brilho 9x9."})
	save_sheet("adv_brilho_open", "ui/adv_brilho_open.png", [icon_glove(16, false)], 0.0,
		{"note": "Fase 10a: O BRILHO APAGOU [ROT world_brilho_apagou] 16x16: a mesma luva em couro sólido, sem halo (como adv_blindado_open)."})
	save_sheet("adv_brilho_open_9", "ui/adv_brilho_open_9.png", [icon_glove(9, false)], 0.0, {"note": "Fase 10a: adv_brilho_open 9x9."})
	save_sheet("icon_style_world_cartola", "ui/icon_style_world_cartola.png", [icon_style("cartola")], 0.0,
		{"note": "Fase 10a: estilo FAIXA CARTOLA (world_cartola, headband_color): faixa roxa com a estrela, com o carimbo do gato (como os estilos do Ringue). Cor sugerida da opção: rampa p0/p1/p2 + estrela y1."})
	save_sheet("icon_style_world_1961", "ui/icon_style_world_1961.png", [icon_style("1961")], 0.0,
		{"note": "Fase 10a: estilo CALÇÃO 1961 (world_1961, shorts_color): creme antigo com a listra azul-marinho e o cós, com o carimbo do gato. Cor sugerida: cream/g3/white + listra b1."})
	save_sheet("icon_world_album", "ui/icon_world_album.png", [icon_album(16)], 0.0,
		{"note": "Fase 10a: botão/objeto do ÁLBUM no Esconderijo (ao lado do Dossiê), 16x16: pasta parda com o gato preto e o elástico (a mesma capa do comic_world_cover)."})
	save_sheet("icon_world_album_9", "ui/icon_world_album_9.png", [icon_album(9)], 0.0, {"note": "Fase 10a: álbum 9x9."})

# ================================================================== 6. A CHAVE DE 3 DEGRAUS (igual à do Ringue, com o globo)
const BR_SIZE := Vector2i(300, 160)
const BR_SLOTS := [Vector2i(22, 98), Vector2i(132, 62), Vector2i(242, 26)]
const TXT_KEY := "CHAVE MUNDIAL"        # [ROT world_name]
const TXT_STEP := "DEGRAU %d"

func frame_slot(img: Image, p: Vector2i, gold: bool) -> void:
	L.R(img, p.x - 1, p.y - 1, 38, 38, "ink")
	L.R(img, p.x, p.y, 36, 36, "y0" if gold else "g2")
	L.R(img, p.x, p.y, 36, 1, "y1" if gold else "g3")
	L.R(img, p.x + 35, p.y, 1, 36, "br2" if gold else "g1")
	L.R(img, p.x + 1, p.y + 1, 34, 34, "ink")
	L.R(img, p.x + 2, p.y + 2, 32, 32, "d1")

func make_bracket() -> void:
	var im: Image = L.blank(BR_SIZE.x, BR_SIZE.y)
	var w := BR_SIZE.x
	var h := BR_SIZE.y
	L.R(im, 0, 0, w, h, "ink")
	L.R(im, 1, 1, w - 2, h - 2, "b0")
	for y in range(2, h - 2):
		for x in range(2, w - 2):
			if bayer(x, y) > 0.9 and (x * 7 + y * 3) % 5 == 0:
				P(im, x, y, "b1")
	L.R(im, 1, 1, w - 2, 1, "b1")
	for c in [Vector2i(4, 4), Vector2i(w - 6, 4), Vector2i(4, h - 6), Vector2i(w - 6, h - 6)]:
		L.R(im, c.x, c.y, 2, 2, "g2")
	# globo com as orelhas do gato no canto
	var g: Image = scaled(icon_globe(16), 2)
	blit(im, g, 10, 8)
	var tw: int = L.text_w(TXT_KEY, 1) + 12
	L.R(im, 52, 10, tw, 11, "cream")
	L.R(im, 52, 20, tw, 1, "g3")
	L.text(im, TXT_KEY, 58, 12, "ink")
	for i in 2:
		var a: Vector2i = BR_SLOTS[i] + Vector2i(36, 18)
		var b: Vector2i = BR_SLOTS[i + 1] + Vector2i(0, 18)
		var mx := (a.x + b.x) / 2
		for seg in [[a, Vector2i(mx, a.y)], [Vector2i(mx, a.y), Vector2i(mx, b.y)], [Vector2i(mx, b.y), b]]:
			var p0: Vector2i = seg[0]
			var p1: Vector2i = seg[1]
			L.line(im, p0.x, p0.y, p1.x, p1.y, "g3")
	for i in 3:
		var p: Vector2i = BR_SLOTS[i]
		frame_slot(im, p, i == 2)
		var lab := TXT_STEP % (i + 1)
		var lw: int = L.text_w(lab, 1)
		L.text(im, lab, p.x + 18 - lw / 2, p.y - 10, "y1" if i == 2 else "g3")
		L.R(im, p.x - 17, p.y + 39, 70, 11, "ink")
		L.R(im, p.x - 16, p.y + 40, 68, 9, "b1")
	for d in [Vector2i(0, -3), Vector2i(0, 3), Vector2i(-3, 0), Vector2i(3, 0), Vector2i(0, 0)]:
		P(im, BR_SLOTS[2].x + 44 + d.x, BR_SLOTS[2].y + 4 + d.y, "y1")
	save_sheet("ui_world_bracket", "chave_mundial/ui_world_bracket.png", [im], 0.0,
		{"slots": [[22, 98], [132, 62], [242, 26]], "slot_size": [36, 36], "portrait_offset": [2, 2], "name_plate": [-17, 39, 70, 11],
		"note": "Fase 10a: a CHAVE MUNDIAL de 3 degraus (o mesmo desenho e as mesmas vagas da ui_ringue_bracket, em azul-noite com o globo de orelhas). Vaga 36x36 (retrato 32x32 em +2,+2), plaquinha do nome 70x11 embaixo (a UI escreve). Vencido = ui_ringue_slot_won por cima (em vaga - (6,0)); trancado = ui_ringue_slot_lock; o ??? do chefe (10b) = ui_world_slot_mystery."})
	for i in 3:
		var a: Image = L.blank(BR_SIZE.x, BR_SIZE.y)
		var p: Vector2i = BR_SLOTS[i]
		L.R(a, p.x - 2, p.y - 2, 40, 2, "y1")
		L.R(a, p.x - 2, p.y + 36, 40, 2, "y0")
		L.R(a, p.x - 2, p.y - 2, 2, 40, "y1")
		L.R(a, p.x + 36, p.y - 2, 2, 40, "y0")
		var lab := TXT_STEP % (i + 1)
		var lw: int = L.text_w(lab, 1)
		L.R(a, p.x + 18 - lw / 2 - 1, p.y - 11, lw + 2, 9, "b0")
		L.text(a, lab, p.x + 18 - lw / 2, p.y - 10, "y1")
		for d in [Vector2i(0, -2), Vector2i(0, 2), Vector2i(-2, 0), Vector2i(2, 0), Vector2i(0, 0)]:
			P(a, p.x + 41 + d.x, p.y + 2 + d.y, "y2" if d == Vector2i.ZERO else "y0")
		save_sheet("ui_world_atual_%d" % (i + 1), "chave_mundial/ui_world_atual_%d.png" % (i + 1), [a], 0.0,
			{"note": "Fase 10a: destaque do DEGRAU ATUAL %d (moldura dourada, nome amarelo e o brilhinho), por cima da ui_world_bracket em 0,0 (como ui_ringue_atual_n)." % (i + 1)})
	# ??? do chefe (10b): céu à noite com uma luz estranha que não é de poste (pista capi_boss_clue)
	var m: Image = L.blank(32, 32)
	L.R(m, 0, 0, 32, 32, "b0")
	for y in 32:
		for x in 32:
			if bayer(x, y) < float(y) / 64.0:
				P(m, x, y, "d1")
	for q in [[4, 4], [26, 6], [20, 3], [7, 14]]:
		P(m, q[0], q[1], "g3")
	L.ellipse(m, 22.5, 8.5, 3.5, 1.5, "ink")
	L.R(m, 20, 8, 6, 1, "y1")
	P(m, 22, 7, "y2")
	for y in range(10, 16):
		for x in range(18, 28):
			if absf(x - 22.5) < (y - 9) * 0.7 and bayer(x, y) < 0.35:
				P(m, x, y, "y0")
	L.ellipse(m, 16.5, 30, 12, 9, "ink")
	L.ellipse(m, 16.5, 15, 6, 7, "ink")
	L.text_center(m, "???", 16, 12, "y1", 1, "ink")
	save_sheet("ui_world_slot_mystery", "chave_mundial/ui_world_slot_mystery.png", [m], 0.0,
		{"note": "Fase 10a: vaga do degrau 3 escondida (night_w3, o chefe da 10b): silhueta com ??? e, no céu, a luz que não é de poste (a pista capi_boss_clue). 32x32, em vaga + (2,2)."})

# ================================================================== 7. PONTO DO CAPUZ no complexo e no templo
## Sem sprite novo: o mesmo capuz no prego (hood_on_nail_gym, 16x22, pivô = cabeça do prego (8,1)). Pontos escolhidos
## ao lado do recorte do vulto de cada local, em parede lisa, fora de pôster e de aparelho; conferidos na prancha.
const ELITE_HOOD := Vector2i(520, 68)
const TEMPLE_HOOD := Vector2i(477, 66)
var HOOD_SHOTS := {}

func make_hood_spots() -> void:
	var hood: Image = load_png(OUT + "gym/hood_on_nail_gym.png").get_region(Rect2i(0, 0, 16, 22))
	var el: Image = load_png(OUT + "elite/elite_bg.png")
	blit(el, load_png(OUT + "elite/wall_poster_james_signed_elite.png").get_region(Rect2i(0, 0, 46, 62)), 340, 66)
	blit(el, load_png(OUT + "gym/wall_clipping_black_cat_gym.png"), 482, 66)
	blit(el, hood, ELITE_HOOD.x - 8, ELITE_HOOD.y - 1)
	HOOD_SHOTS["elite"] = el.get_region(Rect2i(420, 30, 200, 110))
	var te: Image = load_png(MOCK + "fase9c1_templo_hora_night.png")
	te = te.get_region(Rect2i(0, 0, 640, 360))
	blit(te, hood, TEMPLE_HOOD.x - 8, TEMPLE_HOOD.y - 1)
	HOOD_SHOTS["temple"] = te.get_region(Rect2i(400, 20, 200, 150))
	META["_layout"] = {
		"elite_hood_spot": {"point": [ELITE_HOOD.x, ELITE_HOOD.y], "location": "elite", "sprite": "hood_on_nail_gym",
			"anchor": "pivô = cabeça do prego (8,1)", "size": [16, 22], "layer": "wall", "z": -44,
			"click_rect": [ELITE_HOOD.x - 10, ELITE_HOOD.y - 1, 20, 24],
			"note": "Fase 10a: capuz no COMPLEXO, só para a chave mundial. Parede de concreto entre o recorte do vulto (482..504) e a vitrine de cinturões (x >= 534), abaixo do PICO AZUL. Juntar a hood.spot_by_location ao ligar."},
		"temple_hood_spot": {"point": [TEMPLE_HOOD.x, TEMPLE_HOOD.y], "location": "temple", "sprite": "hood_on_nail_gym",
			"anchor": "pivô = cabeça do prego (8,1)", "size": [16, 22], "layer": "wall", "z": -44,
			"click_rect": [TEMPLE_HOOD.x - 10, TEMPLE_HOOD.y - 1, 20, 24],
			"note": "Fase 10a: capuz no TEMPLO, só para a chave mundial. Pilar de pedra da direita do portal, acima do recorte (459,112) e abaixo das bandeirolas. Como o templo é a céu aberto, o capuz no prego do pilar é o mesmo sinal da cidade."},
	}

# ================================================================== PRANCHA DE CONFERÊNCIA
func layered(pre: String, dark: bool, crowd_f: int, with_player: bool) -> Image:
	var d := "_dark" if dark else ""
	var im: Image = (F[pre + d + "_bg"][0] as Image).duplicate() if F.has(pre + d + "_bg") else (F[pre + "_bg"][0] as Image).duplicate()
	if F.has(pre + d + "_crowd_back"):
		blit(im, F[pre + d + "_crowd_back"][crowd_f], 0, CROWD_Y)
	if with_player:
		var pl: Image = load_png(OUT + "fight/fight_player_idle_disc.png").get_region(Rect2i(0, 0, 112, 104))
		blit(im, pl, 296 - 56, 318 - 98)
		var op: Image = pl.duplicate()
		op.flip_x()
		blit(im, op, 346 - 55, 318 - 98)
	if F.has(pre + d + "_ropes_side"):
		blit(im, F[pre + d + "_ropes_side"][0], 0, ROPES_Y)
	if F.has(pre + d + "_crowd_front"):
		blit(im, F[pre + d + "_crowd_front"][crowd_f], 0, FRONT_Y)
	return im

func half(src: Image) -> Image:
	var s: Image = src.duplicate()
	s.resize(src.get_width() / 2, src.get_height() / 2, Image.INTERPOLATE_NEAREST)
	return s

func titulo(im: Image, s: String, x: int, y: int) -> void:
	L.text(im, s, x, y, "y1", 2, "ink")

func nota(im: Image, s: String, x: int, y: int) -> void:
	L.text(im, s, x, y, "g3", 1)

func prancha() -> void:
	var W := 1340
	var im: Image = L.blank(W, 4200)
	im.fill(L.C.d1)
	L.text(im, "10A - PEÇAS DO DIRETOR DE ARTE: GINÁSIO DA RUA 9, TERRAÇO DO SHOPPING, CAPIVARÃO, ÁLBUM, ÍCONES", 14, 10, "y1", 2, "ink")
	nota(im, "GERADO POR CÓDIGO (tools/art/make_arte_fase10a.gd), SÓ A PALETA DE 45, SEM ALFA PARCIAL NEM MODULATE. IDS E NOTAS EM tools/art/fase10a_pecas.json. LUTADOR PADRÃO NO LUGAR DOS VILÕES SÓ PARA A ESCALA.", 14, 34)
	var y := 52
	# 1. ginásio
	titulo(im, "1. GINÁSIO DA RUA 9 (MOMENTO DO NONATO): APAGADO -> AS 5 LUZES ACENDEM UMA POR UMA -> CADEIRAS APLAUDEM", 14, y)
	y += 24
	blit(im, layered("arena_ginasio_rua9", true, 0, false), 14, y)
	blit(im, layered("arena_ginasio_rua9", false, 1, true), 14 + 650, y)
	nota(im, "APAGADO (CAMADAS _DARK_)", 20, y + 4)
	nota(im, "ACESO, CADEIRAS NO QUADRO 1 (BATENDO), LUTADORES NA POSIÇÃO DE LUTA", 670, y + 4)
	y += 366
	var seq: Array = F["ginasio_rua9_lights"]
	for i in 6:
		blit(im, half(seq[i]), 14 + i * 220, y)
		nota(im, "LUZES %d" % i, 18 + i * 220, y + 2)
	y += 186
	var cb: Array = F["arena_ginasio_rua9_crowd_back"]
	blit(im, scaled(cb[0].get_region(Rect2i(0, 0, 220, 40)), 2), 14, y)
	blit(im, scaled(cb[1].get_region(Rect2i(0, 0, 220, 40)), 2), 470, y)
	var bl: Array = F["ginasio_rua9_bulb"]
	blit(im, scaled(bl[0], 6), 930, y)
	blit(im, scaled(bl[1], 6), 1000, y)
	nota(im, "CADEIRAS 2X: QUADRO 0 / QUADRO 1 (O ASSENTO BATE)   LÂMPADA 6X: APAGADA / PISCANDO", 14, y + 84)
	y += 100
	# 2. terraço
	titulo(im, "2. TERRAÇO DO SHOPPING FECHADO (ARENA DA CHAVE): CADEIRAS DA BEIRA DO RINGUE COM O LUGAR DO COELHO", 14, y)
	y += 24
	var tr := layered("arena_noite_mundial", false, 0, true)
	# marca do lugar do coelho (só na prancha)
	for yy in range(COELHO_FLOOR - 50, COELHO_FLOOR - 10):
		for xx in [COELHO_CHAIR_X - 4, COELHO_CHAIR_X + 20]:
			if yy % 3 == 0:
				P(tr, xx, yy, "y1")
	L.text(tr, "COELHO", COELHO_CHAIR_X - 10, COELHO_FLOOR - 58, "y1", 1, "ink")
	blit(im, tr, 14, y)
	var tr2 := layered("arena_noite_mundial", false, 1, false)
	var neon: Array = F["arena_noite_mundial_neon"]
	var npos: Array = META["arena_noite_mundial_neon"]["pos"]
	blit(tr2, neon[1], npos[0], npos[1])
	var sh: Array = F["fx_world_sheet"]
	blit(tr2, sh[1], SHEET_POS.x, SHEET_POS.y)
	blit(im, tr2, 664, y)
	nota(im, "QUADRO 1 DO PÚBLICO, NEON 'NDO' APAGADO, LENÇOL COBRINDO (QUADRO 1)", 670, y + 4)
	y += 366
	for i in 4:
		var fr: Image = L.blank(SHEET_W, SHEET_H)
		fr.fill(L.C.d2)
		blit(fr, sh[i], 0, 0)
		blit(im, half(fr), 14 + i * 240, y)
		nota(im, "LENÇOL %d" % i, 18 + i * 240, y + 2)
	y += 100
	# 3. capivarão
	titulo(im, "3. BUSTO DO CAPIVARÃO (3X): NORMAL / SUSTO / BEBENDO / PENSANDO / DE COSTAS, NA CORTIÇA", 14, y)
	y += 24
	var cap: Array = F["capivarao_bust"]
	var fm: Image = F["capivarao_bust_frame"][0]
	for i in 5:
		var c: Image = fm.duplicate()
		blit(c, cap[i], 4, 4)
		blit(im, scaled(c, 3), 14 + i * 226, y)
	y += 224
	var c1: Image = fm.duplicate()
	blit(c1, cap[0], 4, 4)
	blit(im, c1, 14, y)
	for i in 5:
		blit(im, cap[i], 100 + i * 70, y + 4)
	nota(im, "1X", 14, y + 76)
	y += 92
	# 4. quadrinhos
	titulo(im, "4. ÁLBUM: CAPA / MAGNO / MAGNO RARA / NONATO / NONATO RARA / PÁGINA QUE FALTA (1X), E AS RARAS EM 2X", 14, y)
	y += 24
	var pages := ["comic_world_cover", "comic_w1", "comic_w1_rare", "comic_w2", "comic_w2_rare", "comic_page_missing"]
	for i in pages.size():
		blit(im, F[pages[i]][0], 14 + i * 186, y)
	y += 244
	blit(im, scaled(F["comic_w1"][0], 2), 14, y)
	blit(im, scaled(F["comic_w1_rare"][0], 2), 14 + 362, y)
	blit(im, scaled(F["comic_w2_rare"][0], 2), 14 + 724, y)
	y += 474
	# 5. ícones
	titulo(im, "5. ÍCONES (6X E 1X) E A CHAVE DE 3 DEGRAUS (2X: COM O DEGRAU 2 ATUAL, O 1 VENCIDO, O ??? DA 10B)", 14, y)
	y += 24
	var icons := ["icon_world_key", "icon_world_key_9", "icon_world_clue", "icon_world_clue_empty", "icon_world_clue_9", "icon_world_clue_empty_9",
		"adv_sumico", "adv_sumico_9", "adv_brilho", "adv_brilho_9", "adv_brilho_open", "adv_brilho_open_9",
		"icon_style_world_cartola", "icon_style_world_1961", "icon_world_album", "icon_world_album_9"]
	var x := 14
	for id in icons:
		var ic: Image = F[id][0]
		var bgc: Image = L.blank(ic.get_width() + 2, ic.get_height() + 2)
		bgc.fill(L.C.d2)
		blit(bgc, ic, 1, 1)
		blit(im, scaled(bgc, 6), x, y)
		blit(im, ic, x, y + 112)
		x += bgc.get_width() * 6 + 8
		if x > W - 120:
			x = 14
			y += 140
	y += 140
	var br: Image = (F["ui_world_bracket"][0] as Image).duplicate()
	var won := load_png(OUT + "ringue/ui_ringue_slot_won.png")
	blit(br, F["ui_world_atual_2"][0], 0, 0)
	blit(br, won, BR_SLOTS[0].x - 6, BR_SLOTS[0].y)
	blit(br, F["ui_world_slot_mystery"][0], BR_SLOTS[2].x + 2, BR_SLOTS[2].y + 2)
	blit(im, scaled(br, 2), 14, y)
	blit(im, scaled(F["ui_world_slot_mystery"][0], 4), 640, y)
	y += 330
	# 6. capuz
	titulo(im, "6. PONTO DO CAPUZ (2X): COMPLEXO (%d,%d) E TEMPLO À NOITE (%d,%d), O MESMO hood_on_nail_gym" % [ELITE_HOOD.x, ELITE_HOOD.y, TEMPLE_HOOD.x, TEMPLE_HOOD.y], 14, y)
	y += 24
	blit(im, scaled(HOOD_SHOTS["elite"], 2), 14, y)
	blit(im, scaled(HOOD_SHOTS["temple"], 2), 440, y)
	y += 310
	var notas := [
		"AINDA PEDE PIXEL ARTIST HUMANO: O TRAÇO DE CANETA DAS PÁGINAS (HOJE É TREMIDO POR CONTA; UM ARTISTA FAZ A 'MÃO DE GENTE COMUM' DE VERDADE), O ROSTO DO CAPIVARÃO NAS EXPRESSÕES",
		"(O SUSTO E O PENSANDO SÃO SÓ A CABEÇA INCLINADA/O OLHO NA FRESTA), AS FIGURAS DE PÚBLICO E O VIGIA, E A LUZ DAS LÂMPADAS DO GINÁSIO (FACHO EM 1 PASSO DE RAMPA).",
		"TUDO É UM PNG POR PEÇA, TAMANHOS FIXOS: TROCAR O ARQUIVO NÃO MUDA NADA NO CÓDIGO.",
	]
	for n in notas:
		nota(im, n, 14, y)
		y += 12
	im = im.get_region(Rect2i(0, 0, W, y + 10))
	DirAccess.make_dir_recursive_absolute(MOCK)
	im.save_png(MOCK + "fase10a_pecas.png")
