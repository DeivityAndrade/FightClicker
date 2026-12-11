extends SceneTree
## Fase 10c (Diretor de Arte): MOCKUP das cenas e arenas do chefe final, o CAPITÃO NAUFRÁGIO (proposta 2C de
## docs/fases/fase10a-propostas.md: o pirata que chegou com o navio pelo asfalto e luta no ritmo da maré).
## Modo MOCKUP: não grava nada em assets/, só a prancha docs/arte/mockups/fase10c_cenas.png.
## 2 propostas, cada uma com A ARENA (contrato das arenas: HUD y 0..45 ink, chão livre 200..440, cordas da frente
## 0 px em 200..440, público da frente 0 px em 138..502, mesma geometria do ringue da 10a) e O MOMENTO de impacto:
##   A. A AVENIDA VIRA RIO (conceito do Designer, fase10c-conceito.md): convés de lado; parado (a avenida até o horizonte),
##      o momento (os bueiros cospem água, o navio boia) e navegando (fachadas em loop, viaduto por cima)
##   B. DE FRENTE PARA A PROA (alternativa): o convés visto da popa; momento = as velas abrem e o navio aderna (céu)
## O Naufrágio aqui é SILHUETA DE MARCAÇÃO (o de verdade é do Artista de Personagens). O lutador é o sprite do jogo.
## Só a paleta de 45 (pixel_lib.gd), sem alfa parcial (luz = andar na rampa com dither), sem modulate.
## Rodar headless de uma pasta temporária com project.godot vazio (não importa o projeto):
##   godot --headless --path <tmp_vazio> --script <repo>/tools/art/make_arte_fase10c.gd -- <repo>

const VPY := -28.0
const CANVAS_TOP := 262
const CANVAS_BOT := 342
const XL_B := 104
const XR_B := 536
const POST_H := 66
const ROPE_F := [0.30, 0.61, 0.92]
const SKIRT_BOT := 357
const SP := "assets/sprites/"

var R := ""
var MOCK := ""
var L
var CHECKS: Array = []
var PLAYER: Image
var SCN := {}

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	R = args[0].replace("\\", "/").trim_suffix("/") + "/"
	MOCK = R + "docs/arte/mockups/"
	L = load(R + "tools/art/pixel_lib.gd").new()
	PLAYER = load_png(R + SP + "fight/fight_player_idle_disc.png").get_region(Rect2i(0, 0, 112, 104))
	cena_a()
	cena_b()
	prancha()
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

## luz quente (sódio, lampião, pôr do sol): troca os frios por quentes no facho e sobe 1 no miolo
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
				for key in WARM:
					if col == L.C[key]:
						P(img, x, y, WARM[key])
						break
				if up and t > 0.6 and bayer(x + 1, y + 2) < k * (t - 0.6) * 2.0:
					shd(img, x, y, 1)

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

func clear_im(w: int, h: int) -> Image:
	return L.blank(w, h)

func hud(img: Image) -> void:
	L.R(img, 0, 0, img.get_width(), 46, "ink")

# ------------------------------------------------------------------ gente
func person(img: Image, x: int, feet: int, h: int, body: String, rim: String, arm: int, hat := -1) -> void:
	## figura de costas (ou de longe), sem rosto. arm: 0 baixo, 1 acenando, 2 apontando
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

func head_in_window(img: Image, x: int, y: int, c: String) -> void:
	## cabeça e ombros contra a janela acesa
	L.R(img, x - 2, y + 3, 5, 3, c)
	L.R(img, x - 1, y, 3, 3, c)

# ------------------------------------------------------------------ prédios
## fachada de frente: corpo, cornija, janelas (acesas, escuras, com gente), sacadas com mão-francesa
func facade(img: Image, x: int, w: int, top: int, bot: int, ramp: Array, seed_: int, floors: int, o := {}) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	L.R(img, x, top, w, bot - top, "ink")
	for y in range(top + 1, bot):
		for xx in range(x + 1, x + w - 1):
			var lv := 1.0 + (hsh(xx / 2, y / 3, seed_) - 0.5) * 0.4
			if xx < x + 3:
				lv += 0.5
			P(img, xx, y, rampc(ramp, lv, xx, y))
	# cornija
	L.R(img, x - 1, top, w + 2, 2, ramp[2])
	L.R(img, x - 1, top + 2, w + 2, 1, "ink")
	var shop_h: int = o.get("shop", 24)
	var fh := float(bot - shop_h - top - 6) / floors
	var cols: int = o.get("cols", maxi(2, w / 16))
	var lit_p: float = o.get("lit", 0.5)
	for f in floors:
		var wy := top + 6 + int(f * fh)
		var wh := int(fh * 0.55)
		for c in cols:
			var wx := x + int((c + 0.5) * float(w) / cols) - 3
			var ww := 6
			L.R(img, wx - 1, wy - 1, ww + 2, wh + 2, "ink")
			var r := rng.randf()
			if r < lit_p:
				L.R(img, wx, wy, ww, wh, "y0")
				L.R(img, wx, wy, ww, 1, "y1")
				P(img, wx + 1, wy + 1, "y2")
				if rng.randf() < 0.55:
					head_in_window(img, wx + 3, wy + wh - 6, "d1")
				elif rng.randf() < 0.4:
					L.R(img, wx, wy, 2, wh, "r1")   # cortina
			else:
				L.R(img, wx, wy, ww, wh, "d1" if r < 0.85 else "b0")
				P(img, wx + ww - 2, wy + 1, "b1")
			L.R(img, wx - 1, wy + wh + 1, ww + 2, 1, ramp[2])
			if o.get("balcony", false) and f > 0 and (c + f) % 2 == 0:
				var by := wy + wh + 2
				L.R(img, wx - 3, by, ww + 6, 2, "g1")
				L.R(img, wx - 3, by + 2, ww + 6, 1, "ink")
				for bx in range(wx - 3, wx + ww + 3, 2):
					L.R(img, bx, by - 4, 1, 4, "ink")
				L.R(img, wx - 3, by - 5, ww + 6, 1, "ink")
				P(img, wx - 2, by + 3, "ink")
				P(img, wx + ww + 1, by + 3, "ink")
				if r < lit_p and rng.randf() < 0.6:
					person(img, wx + 2 + rng.randi_range(-1, 2), by, 9, ["b1", "r1", "gr1", "p1"][rng.randi() % 4], "y0", rng.randi() % 2)

# ------------------------------------------------------------------ ringue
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
	## rosa dos ventos pintada na lona (8 pontas), em perspectiva (achatada 0.3)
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
		var lim := (38.0 if big else 24.0) * (1.0 - pt / (TAU / 16.0) * 0.0)
		var wdt := (1.0 - d / lim) * 0.32
		if d < lim and pt < wdt * 0.6 + 0.02:
			return P_(img, x, y, c1 if a < TAU / 16.0 else c2)
	return false

func P_(img: Image, x: int, y: int, c) -> bool:
	P(img, x, y, c)
	return true

func post_wood(img: Image, base: Vector2i, h: int, w: int, front: bool, wrap := "br3") -> void:
	## poste de verga velha, amarrado com voltas de cabo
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

# ------------------------------------------------------------------ o NAUFRÁGIO (silhueta de marcação)
func anchor(im: Image, top: Vector2, s: float, ang: float, c: String) -> void:
	## âncora de cepo: argola, cepo (barra de cima), haste, braços curvos com patas. ang = inclinação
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

func naufragio(pose: String) -> Image:
	## SILHUETA DE MARCAÇÃO (o de verdade é do Artista de Personagens): corpo grande e curvado, chapéu de três pontas,
	## casaco comprido aberto atrás, barba em duas tranças, âncora na corrente. Virado para a esquerda, pés em (70,156).
	var im: Image = L.blank(150, 162)
	var swing := pose == "golpe"
	# âncora e corrente (atrás)
	if swing:
		anchor(im, V(118, 18), 1.1, -2.4, "g1")
		curve(im, [V(98, 56), V(108, 40), V(114, 26)], "g0")
	else:
		anchor(im, V(112, 116), 1.0, 0.25, "g1")
		curve(im, [V(98, 92), V(104, 104), V(110, 112)], "g0")
	# perna de trás, aba do casaco
	cap(im, V(78, 110), V(86, 152), 6.0, "g1")
	L.ellipse(im, 84.0, 155.0, 10.0, 3.5, "g1")
	for y in range(84, 138):
		var t := float(y - 84) / 54.0
		var xl := int(lerpf(66, 64, t))
		var xr := int(lerpf(96, 108, t))
		L.R(im, xl, y, xr - xl, 1, "g1")
	# braço de trás
	if swing:
		cap(im, V(84, 66), V(92, 50), 7.0, "g1")
		cap(im, V(92, 50), V(98, 56), 6.0, "g1")
	else:
		cap(im, V(86, 70), V(94, 86), 7.0, "g1")
		cap(im, V(94, 86), V(98, 94), 6.0, "g1")
	# tronco curvado (barriga grande, costas em arco)
	L.ellipse(im, 72.0, 82.0, 25.0, 27.0, "g2")
	L.ellipse(im, 78.0, 66.0, 20.0, 15.0, "g2")
	# perna da frente
	cap(im, V(62, 104), V(52, 128), 8.0, "g2")
	cap(im, V(52, 128), V(56, 150), 6.5, "g2")
	L.ellipse(im, 48.0, 155.0, 12.0, 3.5, "g2")
	# cabeça projetada à frente, barba
	L.ellipse(im, 56.0, 50.0, 13.0, 12.0, "g2")
	cap(im, V(48, 60), V(44, 76), 4.0, "g2")
	cap(im, V(56, 62), V(54, 78), 4.0, "g2")
	# chapéu de três pontas (rasgado)
	for y in range(26, 42):
		var t := float(y - 26) / 16.0
		var hw := lerpf(10.0, 22.0, t)
		L.R(im, int(58 - hw), y, int(hw * 2), 1, "g1")
	cap(im, V(32, 40), V(84, 40), 2.5, "g1")
	cap(im, V(34, 40), V(30, 34), 2.0, "g1")
	cap(im, V(82, 40), V(88, 33), 2.0, "g1")
	# braço da frente (soco)
	if swing:
		cap(im, V(58, 68), V(40, 84), 8.0, "g2")
		cap(im, V(40, 84), V(22, 78), 7.0, "g2")
		L.ellipse(im, 18.0, 77.0, 8.0, 7.0, "g3")
	else:
		cap(im, V(60, 70), V(46, 88), 8.0, "g2")
		cap(im, V(46, 88), V(32, 80), 7.0, "g2")
		L.ellipse(im, 28.0, 79.0, 8.0, 7.0, "g3")
	vol_shade(im)
	# marcas de leitura: botões, tapa-olho com olho desenhado, faixa do chapéu
	for k in 4:
		P(im, 58 + k * 2, 76 + k * 7, "y1")
	L.R(im, 46, 46, 7, 4, "ink")
	P(im, 49, 47, "white")
	L.line(im, 44, 45, 66, 41, "ink")
	L.R(im, 36, 38, 44, 1, "y0")
	var o: Image = outline_layer(im)
	# o pombo de praça no ombro de trás (marcação)
	pmap(o, 84, 42, [
		"..kkk.....",
		".kgwgk....",
		"kygggk....",
		".kgsggkkk.",
		".kgsssggdk",
		"..kggggkk.",
		"...k.k....",
	], {"k": "ink", "g": "g2", "w": "white", "d": "d2", "y": "y0", "s": "g3"})
	return o

func feet_shadow(im: Image, c: int, w := 18) -> void:
	for yy in range(316, 321):
		for xx in range(c - w, c + w + 1):
			if Vector2((xx - c) / float(w), (yy - 318) / 2.5).length() <= 1.0 and (xx + yy) % 2 == 0:
				shd(im, xx, yy, -2)

func fighters(im: Image, pose: String) -> void:
	feet_shadow(im, 296)
	feet_shadow(im, 352, 24)
	blit(im, PLAYER, 296 - 56, 318 - 98)
	blit(im, naufragio(pose), 352 - 70, 318 - 156)

func compose(bg: Image, ropes: Image, front: Image, pose: String) -> Image:
	var im: Image = bg.duplicate()
	fighters(im, pose)
	blit(im, ropes, 0, 0)
	blit(im, front, 0, 0)
	return im

# ------------------------------------------------------------------ verificações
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
		if not (k as String).begins_with("f"):
			ok[(L.C[k] as Color).to_html(false)] = true
	var n := 0
	for y in img.get_height():
		for x in img.get_width():
			var c: Color = img.get_pixel(x, y)
			if c.a > 0.0 and (c.a < 1.0 or not ok.has(c.to_html(false))):
				n += 1
	CHECKS.append("%s: px fora da paleta ou com alfa parcial = %d" % [nome, n])

func check_layer(im: Image, nome: String, x0: int, x1: int, y0 := 0) -> void:
	var bad := 0
	for y in range(y0, im.get_height()):
		for x in range(x0, x1 + 1):
			if im.get_pixel(x, y).a > 0.0:
				bad += 1
	CHECKS.append("%s: px em x %d..%d = %d" % [nome, x0, x1, bad])

func checks(nome: String, bg: Image, ropes: Image, front: Image) -> void:
	check_hud(bg, nome + " bg")
	check_pal(bg, nome + " bg")
	check_pal(front, nome + " frente")
	check_layer(ropes, nome + " cordas da frente (chão livre)", 200, 440)
	check_layer(front, nome + " público da frente (meio)", 138, 502)

# ================================================================== B. DE FRENTE PARA A PROA (alternativa)
## O navio encalhou atravessado na Avenida, com a proa enfiada no toldo da padaria da calçada de lá. O ringue foi
## montado no convés (lona de vela velha, rosa dos ventos pintada). Estamos no convés olhando para a proa: dos dois
## lados da amurada a avenida parada (ônibus, táxi, caminhão de entrega com os faróis acesos), a calçada de lá com a
## vizinhança, as fachadas com gente nas janelas e sacadas, os prédios altos e a lua cheia.
## Luz: lua fria no alto à direita, postes de sódio quentes na avenida, lampiões do navio pendurados na verga (luz do ringue).
const A_MOON := Vector2(468, 92)
const A_CURB := 206

func hw_a(y: float) -> float:
	## meia largura do convés (da amurada) na linha y: a proa fecha em (320,198)
	return 400.0 * sqrt(maxf(0.0, y - 198.0) / 162.0)

func rail_y_a(x: float) -> float:
	var hw := absf(x - 320.0)
	return 198.0 + 162.0 * pow(hw / 400.0, 2.0)

func a_world(tilt_wind: bool) -> Image:
	var img: Image = L.blank(640, 360)
	L.R(img, 0, 0, 640, 360, "ink")
	for y in range(46, A_CURB):
		for x in 640:
			var t := float(y - 46) / 150.0
			var c := rampc(["ink", "d1", "b0", "b1"], t * 2.1 + 0.1, x, y)
			if y > 150 and bayer(x, y) < (y - 150) / 90.0:
				c = "br0" if c == "b0" or c == "d1" else c
			P(img, x, y, c)
	stars(img, 1031, 48, 130, 220, A_MOON, 40.0)
	glow(img, A_MOON, 14.0, 110.0, 0.55, 1.1)
	moon(img, A_MOON, 17.0)
	# prédios altos de longe (o centro)
	var rng := RandomNumberGenerator.new()
	rng.seed = 2031
	var x := -6
	while x < 646:
		var w := rng.randi_range(22, 46)
		var top := rng.randi_range(70, 128)
		if absf(x - A_MOON.x) < 40:
			top = maxi(top, 122)
		L.R(img, x, top, w, A_CURB - top, "ink")
		for yy in range(top + 1, A_CURB):
			for xx in range(x + 1, x + w - 1):
				P(img, xx, yy, rampc(["ink", "d1", "b0"], 1.1 + (0.4 if xx > x + w - 4 else 0.0), xx, yy))
		L.R(img, x + 1, top, w - 2, 1, "b1")
		for wy in range(top + 4, A_CURB - 4, 5):
			for wx in range(x + 3, x + w - 3, 4):
				var r := rng.randf()
				if r < 0.16:
					L.R(img, wx, wy, 2, 2, "y0")
				elif r < 0.22:
					L.R(img, wx, wy, 2, 2, "b2")
		x += w + rng.randi_range(-4, 6)
	# a torre com a antena e a luz de aviso
	L.R(img, 120, 58, 26, 150, "ink")
	for yy in range(59, A_CURB):
		for xx in range(121, 145):
			P(img, xx, yy, rampc(["ink", "d1", "b0"], 1.0 + (0.6 if xx > 141 else 0.0), xx, yy))
	for wy in range(64, 200, 6):
		for wx in range(124, 142, 4):
			if hsh(wx, wy, 7) < 0.3:
				L.R(img, wx, wy, 2, 3, "y0")
	L.R(img, 132, 40, 1, 18, "g0")
	L.R(img, 130, 50, 5, 1, "g0")
	P(img, 132, 47, "r2")
	glow(img, V(132, 47), 1.0, 5.0, 0.8)
	# fachadas da calçada de lá
	facade(img, -4, 92, 128, A_CURB, ["d1", "br0", "br1"], 11, 3, {"balcony": true, "lit": 0.55, "cols": 4})
	facade(img, 88, 150, 84, A_CURB, ["d1", "d2", "g0"], 12, 5, {"balcony": true, "lit": 0.6, "cols": 7})
	facade(img, 238, 164, 100, A_CURB, ["b0", "b1", "b2"], 13, 3, {"lit": 0.65, "cols": 7, "shop": 40})
	facade(img, 402, 122, 76, A_CURB, ["br0", "br1", "br2"], 14, 5, {"balcony": true, "lit": 0.55, "cols": 5})
	facade(img, 524, 120, 134, A_CURB, ["gr0", "gr1", "gr2"], 15, 2, {"balcony": true, "lit": 0.6, "cols": 4})
	# caixa-d'água em cima do prédio da padaria, em pé nas 4 pernas
	for lx in [300, 304, 334, 338]:
		L.R(img, lx, 84, 2, 16, "ink")
	L.line(img, 302, 98, 336, 86, "d2")
	L.R(img, 296, 66, 46, 19, "ink")
	for yy in range(67, 84):
		for xx in range(297, 341):
			P(img, xx, yy, rampc(["d1", "st0", "st1"], 1.5 - (xx - 297) * 0.03, xx, yy))
	L.R(img, 297, 74, 44, 1, "d1")
	# lojas do térreo: portas de aço baixadas e a PADARIA acesa
	for s in [[4, 80], [96, 66], [166, 66], [410, 52], [466, 52], [532, 104]]:
		var sx: int = s[0]
		var sw: int = s[1]
		L.R(img, sx, A_CURB - 22, sw - 4, 22, "ink")
		for yy in range(A_CURB - 21, A_CURB):
			L.R(img, sx + 1, yy, sw - 6, 1, "st0" if yy % 2 else "st1")
		L.R(img, sx + 1, A_CURB - 21, sw - 6, 1, "st2")
	padaria(img)
	hotel_sign(img, 466, 92)
	# calçada de lá com o meio-fio e os postes de sódio
	L.R(img, 0, A_CURB, 640, 5, "g0")
	L.R(img, 0, A_CURB, 640, 1, "g1")
	L.R(img, 0, A_CURB + 5, 640, 1, "g2")
	for lx in [56, 196, 444, 600]:
		poste(img, lx, A_CURB + 2)
	# asfalto da avenida, com as faixas e a sarjeta molhada
	for y in range(A_CURB + 6, 360):
		for xx in 640:
			var c := rampc(["ink", "d1", "d2"], 0.9 + (hsh(xx / 2, y, 41) - 0.5) * 0.6, xx, y)
			P(img, xx, y, c)
	for dx in range(0, 640, 34):
		L.R(img, dx, 232, 16, 1, "g1")
		L.R(img, dx + 10, 268, 22, 2, "g1")
	# gente na calçada de lá
	var ppl := [[22, 9, 1], [34, 10, 0], [70, 9, 2], [82, 10, 0], [150, 10, 1], [162, 9, 0], [214, 10, 0],
		[228, 9, 1], [412, 10, 1], [424, 9, 0], [436, 10, 0], [482, 9, 2], [520, 10, 1], [560, 9, 0], [574, 10, 1], [620, 9, 0]]
	for p in ppl:
		person(img, p[0], A_CURB + 3, 12 + (p[0] % 3), ["b1", "r1", "gr1", "p1", "br2"][p[0] % 5], "y0", p[2], p[0] % 7 if p[0] % 2 else -1)
	# trânsito parado dos dois lados do navio
	onibus(img, -8, 254)
	carro(img, 128, 236, 46, "r1", true)
	carro(img, 468, 234, 48, "y0", false)
	caminhao(img, 530, 262)
	# luz: sódio dos postes e faróis
	for lx in [56, 196, 444, 600]:
		warm(img, V(lx + 6, 196), 8.0, 46.0, 0.7, 0.8)
	warm(img, V(320, 180), 20.0, 80.0, 0.5, 1.2)
	if tilt_wind:
		vento(img)
	return img

func poste(img: Image, x: int, foot: int) -> void:
	L.R(img, x - 1, foot - 52, 3, 52, "ink")
	L.R(img, x, foot - 52, 1, 52, "g1")
	L.line(img, x, foot - 52, x + 10, foot - 56, "ink")
	L.R(img, x + 6, foot - 58, 9, 3, "ink")
	L.R(img, x + 7, foot - 56, 7, 2, "y1")
	P(img, x + 9, foot - 55, "y2")

func padaria(img: Image) -> void:
	## a padaria: vitrine acesa com pão nas prateleiras, toldo listrado rasgado pelo gurupés, letreiro PADARIA
	var x0 := 246
	var x1 := 394
	L.R(img, x0, A_CURB - 34, x1 - x0, 34, "ink")
	for yy in range(A_CURB - 33, A_CURB):
		for xx in range(x0 + 1, x1 - 1):
			P(img, xx, yy, rampc(["y0", "y1", "y2"], 1.3 - (yy - (A_CURB - 33)) * 0.03, xx, yy))
	for sy in [A_CURB - 26, A_CURB - 17]:
		L.R(img, x0 + 4, sy, x1 - x0 - 8, 1, "br1")
		for bx in range(x0 + 6, x1 - 6, 5):
			if hsh(bx, sy, 3) < 0.7:
				L.R(img, bx, sy - 2, 3, 2, "br3")
				P(img, bx + 1, sy - 2, "y1")
	L.R(img, 314, A_CURB - 30, 12, 30, "br0")
	L.R(img, 315, A_CURB - 29, 10, 29, "br1")
	# o balconista olhando o navio
	person(img, 288, A_CURB - 1, 14, "white", "y2", 0)
	person(img, 352, A_CURB - 1, 13, "cream", "y2", 2)
	# toldo
	for yy in range(A_CURB - 46, A_CURB - 34):
		var t := float(yy - (A_CURB - 46)) / 12.0
		var xl := lerpf(x0 + 6, x0 - 6, t)
		var xr := lerpf(x1 - 6, x1 + 6, t)
		for xx in range(int(xl), int(xr)):
			var stripe := posmod(int((xx - 320) / lerpf(5.0, 6.0, t)), 2) == 0
			P(img, xx, yy, ("r2" if stripe else "cream") if t < 0.85 else ("r1" if stripe else "g3"))
	for xx in range(x0 - 6, x1 + 6, 3):
		P(img, xx, A_CURB - 34, "ink")
	# rasgo do toldo (onde o gurupés entrou)
	for yy in range(A_CURB - 46, A_CURB - 35):
		for xx in range(310, 332):
			var d := absf(xx - 321.0) - (A_CURB - 35 - yy) * 0.25
			if d < 7.0 and hsh(xx, yy, 9) < 0.8:
				P(img, xx, yy, "ink" if d < 5.0 else "r0")
	# letreiro
	L.R(img, 274, A_CURB - 66, 94, 16, "ink")
	L.R(img, 275, A_CURB - 65, 92, 14, "r0")
	L.text_center(img, "PADARIA", 321, A_CURB - 62, "y1", 1)
	L.R(img, 284, A_CURB - 50, 1, 4, "ink")
	L.R(img, 358, A_CURB - 50, 1, 4, "ink")
	glow(img, V(321, A_CURB - 58), 10.0, 40.0, 0.6, 2.2)

func hotel_sign(img: Image, x: int, y: int) -> void:
	L.R(img, x - 8, y + 10, 8, 2, "ink")
	L.R(img, x, y, 12, 46, "ink")
	L.R(img, x + 1, y + 1, 10, 44, "b0")
	var s := "HOTEL"
	for i in s.length():
		L.text_center(img, s[i], x + 6, y + 3 + i * 8, "b3", 1)
	glow(img, V(x + 6, y + 23), 6.0, 24.0, 0.5, 0.7)

func carro(img: Image, x: int, bot: int, w: int, c: String, right: bool) -> void:
	## carro de lado, parado, faróis acesos
	var h := 14
	L.R(img, x, bot - h + 5, w, h - 7, "ink")
	L.R(img, x + 1, bot - h + 6, w - 2, h - 9, c)
	L.R(img, x + 1, bot - h + 6, w - 2, 1, L.shade(L.C[c], 1))
	L.R(img, x + 9, bot - h, w - 20, 6, "ink")
	L.R(img, x + 10, bot - h + 1, w - 22, 4, "b1")
	L.R(img, x + w / 2, bot - h + 1, 1, 4, "ink")
	head_in_window(img, x + w / 2 - 6, bot - h + 1, "d1")
	for wx in [x + 8, x + w - 9]:
		L.ellipse(img, wx + 0.5, bot - 1.5, 4.0, 4.0, "ink")
		P(img, wx, bot - 2, "g1")
	var fx := x + w - 2 if right else x + 1
	L.R(img, fx, bot - h + 7, 2, 2, "y2")
	glow(img, V(fx + (6 if right else -6), bot - h + 8), 2.0, 12.0, 0.8, 1.4)
	L.R(img, (x + 1 if right else x + w - 2), bot - h + 7, 1, 2, "r2")

func onibus(img: Image, x: int, bot: int) -> void:
	## ônibus de linha parado, janelas acesas cheias de gente olhando
	var w := 128
	var h := 40
	L.R(img, x, bot - h, w, h - 4, "ink")
	L.R(img, x + 1, bot - h + 1, w - 2, h - 6, "gr1")
	L.R(img, x + 1, bot - h + 1, w - 2, 2, "gr2")
	L.R(img, x + 1, bot - 14, w - 2, 3, "y0")
	for wx in range(x + 6, x + w - 10, 15):
		L.R(img, wx, bot - h + 6, 12, 13, "ink")
		L.R(img, wx + 1, bot - h + 7, 10, 11, "y1")
		head_in_window(img, wx + 4 + (wx % 3), bot - h + 12, "d1")
		if wx % 2 == 0:
			head_in_window(img, wx + 8, bot - h + 13, "br0")
	L.R(img, x + w - 12, bot - h + 6, 10, 24, "ink")
	L.R(img, x + w - 11, bot - h + 7, 8, 22, "b1")
	L.R(img, x + w - 12, bot - h - 4, 30, 4, "ink")
	L.text(img, "AV.", x + 30, bot - h - 9, "y1", 1)
	for wx in [x + 20, x + 96]:
		L.ellipse(img, wx + 0.5, bot - 3.5, 6.0, 6.0, "ink")
		L.ellipse(img, wx + 0.5, bot - 3.5, 2.0, 2.0, "g1")
	# gente que subiu no teto do ônibus para ver
	for p in [[x + 30, 0], [x + 44, 1], [x + 70, 1], [x + 86, 0], [x + 104, 2]]:
		person(img, p[0], bot - h, 14, ["r1", "b2", "gr2", "p1", "br2"][p[0] % 5], "y0", p[1])

func caminhao(img: Image, x: int, bot: int) -> void:
	## caminhão de entrega parado (voltado para a esquerda), baú com a lona, faróis
	L.R(img, x, bot - 44, 76, 38, "ink")
	L.R(img, x + 1, bot - 43, 74, 36, "st1")
	L.R(img, x + 1, bot - 43, 74, 2, "st2")
	L.R(img, x + 4, bot - 34, 66, 12, "b1")
	L.text(img, "MUDANÇA", x + 8, bot - 31, "white", 1)
	L.R(img, x - 22, bot - 28, 24, 22, "ink")
	L.R(img, x - 21, bot - 27, 22, 20, "r1")
	L.R(img, x - 19, bot - 25, 12, 8, "b1")
	head_in_window(img, x - 13, bot - 23, "d1")
	L.R(img, x - 22, bot - 12, 2, 3, "y2")
	glow(img, V(x - 30, bot - 11), 2.0, 14.0, 0.8, 1.2)
	for wx in [x - 12, x + 16, x + 60]:
		L.ellipse(img, wx + 0.5, bot - 4.5, 6.0, 6.0, "ink")
		L.ellipse(img, wx + 0.5, bot - 4.5, 2.0, 2.0, "g1")
	for p in [[x + 14, 1], [x + 30, 0], [x + 48, 1]]:
		person(img, p[0], bot - 44, 14, ["b2", "r2", "gr2"][p[0] % 3], "y0", p[1])

func vento(img: Image) -> void:
	## o vento da avenida: jornais voando, um chapéu, as roupas do varal
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	for i in 26:
		var x := rng.randi_range(0, 630)
		var y := rng.randi_range(60, 200)
		var a := rng.randf_range(-0.5, 0.5)
		for k in 7:
			for j in 5:
				var px := x + int(k * cos(a) - j * sin(a))
				var py := y + int(k * sin(a) + j * cos(a))
				P(img, px, py, "cream" if (j == 2 and k % 2 == 0) == false else "g1")
		P(img, x, y, "white")
	for i in 40:
		var x := rng.randi_range(0, 600)
		var y := rng.randi_range(60, 230)
		var ln := rng.randi_range(10, 30)
		for k in ln:
			if (k + i) % 3 != 0:
				shd(img, x + k, y + int(k * 0.12), 1)

## o navio (camada própria: tudo que é do navio fica parado quando o mundo aderna no momento)
func a_ship(sails: bool) -> Image:
	var img: Image = L.blank(640, 360)
	# convés
	for y in range(198, 360):
		var hw := hw_a(y)
		for x in range(maxi(0, int(320 - hw)), mini(640, int(320 + hw) + 1)):
			var xb := 320.0 + (x - 320.0) / kf(y)
			var pl := int(floor(xb / 14.0))
			var seam := fposmod(xb, 14.0) < 14.0 * 0.09 / kf(y) + 0.6
			var lv := 1.5 + (hsh(pl, int(y / (4.0 + kf(y) * 14.0)), 51) - 0.5) * 0.7 + (y - 200) * 0.006
			var c := rampc(["ink", "br0", "br1", "br2"], lv, x, y)
			if seam:
				c = "ink" if y > 240 else "br0"
			if int(y + pl * 7) % 61 == 0:
				c = "br0"
			P(img, x, y, c)
	# castelo de proa (convés elevado) e a parede dele com a porta e as escotilhas
	var fy := 226
	var fhw := hw_a(fy)
	var top := 210
	for y in range(top - 8, top):
		var hw := hw_a(y + 4) * 0.98
		L.R(img, int(320 - hw), y, int(hw * 2), 1, rampc(["br0", "br1"], 1.0, 0, y))
	L.R(img, int(320 - fhw), top, int(fhw * 2), fy - top, "ink")
	for yy in range(top + 1, fy):
		for xx in range(int(320 - fhw) + 1, int(320 + fhw)):
			var c := rampc(["br0", "br1", "br2"], 1.2 + (0.3 if (xx % 9) == 0 else 0.0) - (0.6 if (xx % 9) == 8 else 0.0), xx, yy)
			P(img, xx, yy, c)
	L.R(img, int(320 - fhw), top, int(fhw * 2), 2, "br3")
	L.R(img, int(320 - fhw), top + 2, int(fhw * 2), 1, "ink")
	# balaustrada do castelo
	L.R(img, int(320 - fhw) + 4, top - 9, int(fhw * 2) - 8, 2, "br2")
	L.R(img, int(320 - fhw) + 4, top - 7, int(fhw * 2) - 8, 1, "ink")
	for bx in range(int(320 - fhw) + 6, int(320 + fhw) - 4, 7):
		L.R(img, bx, top - 7, 2, 7, "br1")
		P(img, bx, top - 7, "br3")
	# porta e escotilhas acesas (a cabine)
	L.R(img, 312, top + 3, 17, fy - top - 3, "ink")
	L.R(img, 313, top + 4, 15, fy - top - 4, "br0")
	L.R(img, 315, top + 6, 11, 5, "y0")
	for px in [250, 290, 352, 392]:
		L.ellipse(img, px + 0.5, top + 8.5, 4.0, 4.0, "ink")
		L.ellipse(img, px + 0.5, top + 8.5, 3.0, 3.0, "y1")
		P(img, px - 1, top + 7, "y2")
		L.ring(img, px + 0.5, top + 8.5, 4.0, 4.0, 1.0, "y0")
	# o sino da proa na armação (2 pés e a travessa)
	L.R(img, 360, top - 26, 2, 18, "ink")
	L.R(img, 376, top - 26, 2, 18, "ink")
	L.R(img, 358, top - 28, 22, 3, "br1")
	L.R(img, 358, top - 28, 22, 1, "br3")
	L.R(img, 364, top - 25, 10, 2, "ink")
	L.trap(img, top - 23, top - 15, 365, 373, 362, 376, "y0")
	L.R(img, 363, top - 23, 2, 7, "y1")
	L.R(img, 362, top - 15, 15, 1, "br1")
	# amuradas (parede do costado, face de dentro), com a borda de cima e os cunhos
	for x in 640:
		var ry := rail_y_a(x)
		if ry > 362:
			continue
		var h := 4.0 + 14.0 * (ry - 198.0) / 162.0
		for yy in range(int(ry - h), int(ry) + 1):
			var t := float(yy - (ry - h)) / h
			var c := rampc(["ink", "br0", "br1"], 1.6 - t * 1.0 + (0.4 if x < 320 else 0.0), x, yy)
			if posmod(int((320.0 + (x - 320.0) / kf(ry)) / 22.0), 2) == 0 and t > 0.2 and hsh(x / 3, yy, 2) < 0.1:
				c = "br0"
			P(img, x, yy, c)
		P(img, x, int(ry - h), "br3" if x > 320 else "y0")
		P(img, x, int(ry - h) - 1, "ink")
		P(img, x, int(ry - h) + 1, "br2")
	# mastro grande atrás do ringue, cintas de ferro
	var mx := 320
	for yy in range(46, 248):
		var w := 4 if yy < 120 else 5
		L.R(img, mx - w - 1, yy, w * 2 + 2, 1, "ink")
		L.R(img, mx - w, yy, w * 2, 1, "br1")
		P(img, mx - w, yy, "br3")
		P(img, mx - w + 1, yy, "br2")
		P(img, mx + w - 1, yy, "br0")
		if yy % 32 == 0:
			L.R(img, mx - w - 1, yy, w * 2 + 2, 2, "st1")
	# gurupés e figura de proa
	cap(img, V(320, 202), V(316, 152), 3.0, "ink")
	cap(img, V(320, 202), V(316, 152), 2.0, "br1")
	curve(img, [V(319, 202), V(315, 152)], "br3")
	L.R(img, 314, 154, 6, 3, "g3")      # vela da bujarrona enrolada
	L.R(img, 314, 160, 6, 3, "g3")
	L.R(img, 315, 170, 4, 3, "g3")
	# a figura de proa: uma sereia de madeira olhando para a padaria
	L.ellipse(img, 320.5, 199.5, 4.0, 4.0, "ink")
	L.ellipse(img, 320.5, 199.5, 3.0, 3.0, "y0")
	P(img, 319, 198, "y1")
	# vergas
	for v in [[64, 156, 4, 7], [128, 140, 5, 9]]:
		var vy: int = v[0]
		var half_w: int = 320 - v[1]
		L.R(img, mx - half_w, vy - 1, half_w * 2, v[2] + 2, "ink")
		L.R(img, mx - half_w + 1, vy, half_w * 2 - 2, v[2], "br1")
		L.R(img, mx - half_w + 1, vy, half_w * 2 - 2, 1, "br3")
		if not sails:
			# vela enrolada na verga, presa com os rizes
			var sy: int = vy + v[2]
			L.R(img, mx - half_w + 4, sy, half_w * 2 - 8, v[3], "ink")
			for xx in range(mx - half_w + 5, mx + half_w - 4):
				for yy in range(sy, sy + v[3] - 1):
					var lv := 2.4 - absf(yy - sy - v[3] * 0.4) * 0.5 + (hsh(xx / 5, 0, vy) - 0.5) * 0.6
					P(img, xx, yy, rampc(["g1", "g2", "g3", "cream"], lv, xx, yy))
				if xx % 16 == 0:
					L.R(img, xx, sy, 1, v[3], "br0")
		# amantilhos (do topo do mastro às pontas da verga)
		curve(img, [V(mx, 46), V(mx - half_w + 2, vy)], "br0")
		curve(img, [V(mx, 46), V(mx + half_w - 2, vy)], "br0")
		# estribo (o cabo frouxo embaixo da verga)
		rope(img, V(mx - half_w + 4, vy + v[2] + v[3] + 1), V(mx - 6, vy + v[2] + v[3] + 1), 4.0, "br0")
		rope(img, V(mx + 6, vy + v[2] + v[3] + 1), V(mx + half_w - 4, vy + v[2] + v[3] + 1), 4.0, "br0")
	# estai da bujarrona: do mastro ao gurupés
	curve(img, [V(mx - 2, 70), V(316, 152)], "br0")
	# enxárcias: do topo do mastro às amuradas, com os enfrechates
	for sg in [-1, 1]:
		var feet := []
		for k in 4:
			var fx: float = 320.0 + sg * (196.0 + k * 10.0)
			feet.append(V(fx, rail_y_a(fx) - 6.0 - k))
		var tops := []
		for k in 4:
			tops.append(V(320 + sg * (6 + k), 70 + k * 4))
		for k in 4:
			curve(img, [tops[k], feet[k]], "br0")
		for t in range(1, 22):
			var tt := float(t) / 22.0
			var a: Vector2 = (tops[0] as Vector2).lerp(feet[0], tt)
			var b: Vector2 = (tops[3] as Vector2).lerp(feet[3], tt)
			curve(img, [a, b], "br0", func(x, y): return hsh(x, y, 5) < 0.85)
		# a chapa onde a enxárcia prende no costado
		for f in feet:
			L.R(img, int(f.x) - 1, int(f.y), 3, 4, "st1")
	# os 2 lampiões pendurados na verga de baixo (a luz do ringue) e o da proa
	for lx in [204, 436]:
		curve(img, [V(lx, 136), V(lx, 162)], "ink")
		lampiao(img, lx, 162)
	curve(img, [V(366, 190), V(366, 197)], "ink")
	if sails:
		velas(img)
	# barris, rolos de cabo e o canhão no convés (fora do ringue)
	barril(img, 62, 292)
	barril(img, 84, 284)
	barril(img, 44, 280)
	rolo(img, 118, 264)
	canhao(img, 566, 284)
	rolo(img, 530, 262)
	caixote(img, 590, 304)
	return img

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
	L.R(img, x - 14, bot - 22, 28, 22, "ink")
	L.R(img, x - 13, bot - 21, 26, 20, "br2")
	L.R(img, x - 13, bot - 21, 26, 1, "br3")
	for yy in [bot - 14, bot - 7]:
		L.R(img, x - 13, yy, 26, 1, "br1")
	L.line(img, x - 12, bot - 2, x + 11, bot - 20, "br1")
	L.text(img, "RUM", x - 8, bot - 12, "br0", 1)

func canhao(img: Image, x: int, bot: int) -> void:
	## canhão velho na carreta de madeira, virado para a amurada (o costado da direita)
	L.R(img, x - 16, bot - 10, 32, 8, "ink")
	L.R(img, x - 15, bot - 9, 30, 6, "br1")
	L.R(img, x - 15, bot - 9, 30, 1, "br2")
	for wx in [x - 10, x + 10]:
		L.ellipse(img, wx + 0.5, bot - 1.5, 4.0, 4.0, "ink")
		L.ellipse(img, wx + 0.5, bot - 1.5, 2.5, 2.5, "br2")
	cap(img, V(x - 14, bot - 13), V(x + 20, bot - 22), 5.0, "ink")
	cap(img, V(x - 14, bot - 13), V(x + 20, bot - 22), 4.0, "d2")
	curve(img, [V(x - 14, bot - 16), V(x + 20, bot - 25)], "g1")
	L.ellipse(img, x - 18.5, bot - 12.5, 3.0, 3.0, "d2")
	# pilha de balas
	for b in [[x - 26, bot - 2], [x - 20, bot - 2], [x - 23, bot - 7]]:
		L.ellipse(img, b[0] + 0.5, b[1] + 0.5, 3.0, 3.0, "ink")
		L.ellipse(img, b[0] + 0.5, b[1] - 0.5, 2.0, 2.0, "d2")
		P(img, b[0] - 1, b[1] - 1, "g1")

func velas(img: Image) -> void:
	## O MOMENTO: as velas caem das vergas e enchem com o vento da avenida. A gávea (64..124) e o traquete (128..206),
	## barriga para a frente (vemos o lado de trás, côncavo), remendos, a âncora pintada, as escotas até as amuradas.
	var mx := 320
	for v in [[68, 124, 160, 168, 5.0], [134, 200, 176, 186, 8.0]]:
		var y0: int = v[0]
		var y1: int = v[1]
		var hw0: float = v[2]
		var hw1: float = v[3]
		var belly: float = v[4]
		for y in range(y0, y1 + int(belly) + 1):
			var t := float(y - y0) / float(y1 - y0)
			var hw := lerpf(hw0, hw1, clampf(t, 0.0, 1.0)) + sin(clampf(t, 0.0, 1.0) * PI) * 6.0
			for x in range(int(mx - hw), int(mx + hw) + 1):
				var u := (x - mx) / hw
				var ybot := y1 + belly * (1.0 - u * u)
				if y > ybot:
					continue
				# luz: o vento estufa no meio (mais claro), as bordas dobram (sombra), a lua atrás à direita
				var lv := 2.3 - absf(u) * 1.1 + sin(u * 9.0 + t * 2.0) * 0.25
				var dm := Vector2(x, y).distance_to(A_MOON + V(0, 0))
				if dm < 70.0:
					lv += (1.0 - dm / 70.0) * 1.6
				var c: Variant = rampc(["g1", "g2", "g3", "cream", "white"], lv, x, y)
				# costuras verticais (os panos) seguindo a barriga
				var seam := fposmod(u * 9.0, 1.0)
				if seam < 0.06:
					c = L.shade(L.col(c), -1)
				if y >= ybot - 1 or absf(u) > 0.985:
					c = "ink"
				P(img, x, y, c)
		# a sombra do pano de cima no de baixo
	# remendos e a âncora pintada no traquete
	for r in [[226, 92, 14, 10, "br2"], [388, 80, 10, 12, "b1"], [420, 160, 16, 12, "r1"], [244, 170, 12, 9, "gr1"]]:
		L.R(img, r[0] - 1, r[1] - 1, r[2] + 2, r[3] + 2, "ink")
		L.R(img, r[0], r[1], r[2], r[3], r[4])
		for k in range(0, r[2], 2):
			P(img, r[0] + k, r[1], "cream")
			P(img, r[0] + k, r[1] + r[3] - 1, "cream")
	anchor(img, V(320, 146), 1.25, 0.0, "r0")
	anchor(img, V(320, 145), 1.25, 0.0, "ink")
	# escotas: dos punhos do traquete às amuradas
	for sg in [-1, 1]:
		var clew := V(320 + sg * 184, 200)
		var fx: float = 320.0 + sg * 236.0
		rope(img, clew, V(fx, rail_y_a(fx) - 8.0), -4.0, "ink")

func a_ring(img: Image, front: Image) -> void:
	ring(img, front, {
		"skirt": func(im: Image) -> void:
			L.R(im, XL_B - 2, CANVAS_BOT + 1, XR_B - XL_B + 5, SKIRT_BOT - CANVAS_BOT, "ink")
			for y in range(CANVAS_BOT + 2, SKIRT_BOT):
				for x in range(XL_B - 1, XR_B + 2):
					var c := rampc(["br0", "br1"], 1.0 + (0.4 if (y - CANVAS_BOT) % 5 == 1 else 0.0), x, y)
					if (y - CANVAS_BOT) % 5 == 0:
						c = "ink"
					if x % 24 == 0 and (y - CANVAS_BOT) % 5 == 2:
						c = "y0"
					P(im, x, y, c)
			for x in range(XL_B - 1, XR_B + 2):
				P(im, x, CANVAS_BOT + 2, "br3" if x % 3 else "br2"),
		"canvas": func(im: Image, x: int, y: int) -> void:
			var xb := 320.0 + (x - 320.0) / kf(y)
			var c := rampc(["g2", "g3", "cream"], 1.3 + (hsh(int(xb / 6), y / 3, 61) - 0.5) * 0.5, x, y)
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

func a_front_layer(img: Image) -> void:
	## o público da frente: vizinhos que subiram a bordo (de costas), só nos cantos
	person(img, 22, 360, 40, "b1", "b3", 0, 1)
	person(img, 52, 362, 46, "r1", "b3", 1)
	person(img, 104, 366, 36, "gr1", "y0", 0, 3)
	# a senhora com o saco de pão e o cachorro
	person(img, 546, 364, 42, "p1", "b3", 0, 4)
	L.R(img, 556, 344, 10, 12, "ink")
	L.R(img, 557, 345, 8, 10, "cream")
	L.R(img, 558, 343, 3, 3, "br3")
	person(img, 590, 360, 48, "br1", "b3", 2, 0)
	person(img, 622, 362, 40, "d2", "y0", 1)
	# o cachorro de costas
	L.ellipse(img, 520.5, 352.5, 7.0, 5.0, "ink")
	L.ellipse(img, 520.5, 352.5, 6.0, 4.0, "br2")
	L.ellipse(img, 520.5, 345.5, 4.0, 4.0, "ink")
	L.ellipse(img, 520.5, 345.5, 3.0, 3.0, "br2")
	P(img, 517, 341, "br1")
	P(img, 524, 341, "br1")
	L.R(img, 527, 349, 4, 1, "br2")

func a_light(img: Image, sails: bool) -> void:
	for lx in [204, 436]:
		warm(img, V(lx, 168), 10.0, 120.0, 0.55, 1.0)
	warm(img, V(320, 296), 60.0, 190.0, 0.45, 2.4)
	glow(img, V(320, 300), 30.0, 150.0, 0.5, 2.4, func(x, y): return in_canvas(x, y))
	dark(img, V(320, 250), 260.0, 420.0, 0.6, 1.3)
	if sails:
		glow(img, A_MOON, 10.0, 90.0, 0.6, 1.0)

func rotate_img(src: Image, ang: float, pivot: Vector2) -> Image:
	var out: Image = src.duplicate()
	var c := cos(ang)
	var s := sin(ang)
	for y in range(46, 360):
		for x in 640:
			var v := Vector2(x, y) - pivot
			var sx := int(round(pivot.x + v.x * c + v.y * s))
			var sy := int(round(pivot.y - v.x * s + v.y * c))
			sx = clampi(sx, 0, 639)
			sy = clampi(sy, 46, 359)
			out.set_pixel(x, y, src.get_pixel(sx, sy))
	return out

func cena_b() -> void:
	var front: Image = L.blank(640, 360)
	var ropes: Image = L.blank(640, 360)
	# arena
	var bg: Image = a_world(false)
	blit(bg, a_ship(false), 0, 0)
	a_ring(bg, ropes)
	a_light(bg, false)
	hud(bg)
	a_front_layer(front)
	checks("B arena", bg, ropes, front)
	SCN["b_arena"] = compose(bg, ropes, front, "guarda")
	SCN["b_arena_vazia"] = bg
	# momento: o mundo aderna 6 graus (o navio é a câmera), as velas abertas
	var w: Image = rotate_img(a_world(true), deg_to_rad(-6.0), V(320, 330))
	blit(w, a_ship(true), 0, 0)
	var r2: Image = L.blank(640, 360)
	a_ring(w, r2)
	a_light(w, true)
	hud(w)
	SCN["b_momento"] = compose(w, r2, front, "golpe")


# ================================================================== A. A AVENIDA VIRA RIO (conceito do Designer, fase10c-conceito.md §2.3/2.4)
## O navio encalhou atravessado na Avenida do Rio (o rio canalizado corre por baixo). O ringue está no convés, entre os
## 2 mastros; as cordas são cabos do navio presos nos cabeços e no cabrestante. Câmera de lado no convés: PARADO, por cima
## da amurada vemos a avenida até o horizonte (o navio está atravessado, então o costado olha para a avenida). NAVEGANDO,
## o navio virou e segue pela avenida: as fachadas passam da direita para a esquerda (loop em camadas).
const N_HOR := 150.0
const N_CAM := 72.0
const N_KX := 230.0
const N_RAIL := 220
const N_DECK := 240
const N_MOON := Vector2(430, 82)
const N_MAST := [50, 592]

func n_gy(z: float) -> float:
	return N_HOR + N_CAM / z

func n_x(X: float, z: float) -> float:
	return 320.0 + X * N_KX / z

func n_y(h: float, z: float) -> float:
	return N_HOR + (N_CAM - h) / z

func n_sky(img: Image, moon_c: Vector2, y1: int) -> void:
	L.R(img, 0, 0, 640, 360, "ink")
	for y in range(46, y1):
		for x in 640:
			var t := float(y - 46) / float(y1 - 46)
			var c := rampc(["ink", "d1", "b0", "b1"], t * 2.3 + 0.1, x, y)
			P(img, x, y, c)
	stars(img, 1101, 48, y1 - 20, 240, moon_c, 40.0)
	glow(img, moon_c, 14.0, 120.0, 0.6, 1.1)
	moon(img, moon_c, 16.0)

## segmentos dos prédios de cada lado: [z0, z1, altura, rampa]
const N_SEG_L := [[1.0, 1.45, 150.0, ["d1", "br0", "br1"]], [1.45, 2.1, 210.0, ["d1", "d2", "g0"]], [2.1, 2.9, 130.0, ["b0", "b1", "b2"]],
	[2.9, 4.2, 260.0, ["d1", "br0", "br1"]], [4.2, 6.0, 170.0, ["gr0", "gr1", "gr2"]], [6.0, 9.0, 300.0, ["d1", "d2", "g0"]], [9.0, 60.0, 220.0, ["ink", "d1", "b0"]]]
const N_SEG_R := [[1.0, 1.6, 120.0, ["gr0", "gr1", "gr2"]], [1.6, 2.4, 240.0, ["br0", "br1", "br2"]], [2.4, 3.3, 160.0, ["d1", "d2", "g0"]],
	[3.3, 4.8, 200.0, ["b0", "b1", "b2"]], [4.8, 7.5, 280.0, ["d1", "br0", "br1"]], [7.5, 60.0, 200.0, ["ink", "d1", "b0"]]]

func n_facades(img: Image) -> void:
	for side in [-1, 1]:
		var segs: Array = N_SEG_L if side < 0 else N_SEG_R
		for x in range(0, 640):
			if (x - 320) * side <= 2:
				continue
			var z := 1.3 * N_KX / absf(x - 320.0)
			if z < 1.0:
				continue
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
			var edge := absf(z - s[0]) < 0.012 * z or absf(z - s[1]) < 0.012 * z
			for y in range(maxi(46, yt), yb + 1):
				var h := N_CAM - (y - N_HOR) * z
				var lv := 1.1 + 0.5 / z
				var c := rampc(ramp, lv, x, y)
				var fl := int(h / 22.0)
				var fh := fposmod(h, 22.0)
				var wc := fposmod(z * 3.2, 1.0)
				if h < 24.0:
					var shop := int(z * 1.6)
					if fh < 20.0:
						if hsh(shop, si, side + 9) < 0.3:
							c = rampc(["y0", "y1"], 1.0 - fh / 30.0, x, y)
						else:
							c = "st1" if posmod(y, 2) == 0 else "st0"
					if fh >= 20.0:
						c = ramp[2]
				elif fh > 8.0 and fh < 18.0 and wc > 0.3 and wc < 0.72 and h < H - 8.0:
					var col := int(z * 3.2)
					var r := hsh(col, fl, si * 7 + side)
					if r < 0.45:
						c = "y1" if fh > 15.0 else "y0"
						if r < 0.15 and fh < 14.0 and absf(wc - 0.5) < 0.12:
							c = "d1"
					else:
						c = "d1" if r < 0.85 else "b1"
				elif fh <= 1.2 and h > 24.0:
					c = ramp[0]
				if y <= yt + 1:
					c = ramp[2] if y == yt else "ink"
				if edge:
					c = "ink"
				P(img, x, y, c)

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

func n_ground(img: Image, water: bool) -> void:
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
			if water and ax < 1.06:
				continue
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

func n_water(img: Image) -> void:
	## a avenida virou rio: espelho do que está acima do horizonte, com ondulação e o caminho da lua
	var ref: Image = img.duplicate()
	for y in range(int(N_HOR) + 1, 360):
		var z := N_CAM / (y - N_HOR)
		for x in 640:
			var X := (x - 320.0) * z / N_KX
			if absf(X) >= 1.06:
				continue
			var wob := int(round(sin(y * 0.9 + x * 0.05) * (1.0 + 3.0 / z)))
			var sy := int(2.0 * N_HOR - y)
			sy = clampi(sy + int(sin(x * 0.3 + y) * 1.5), 46, 359)
			var c: Color = ref.get_pixel(clampi(x + wob, 0, 639), sy)
			c = L.shade(c, -1)
			if c == L.C["ink"] or c == L.C["d1"]:
				c = L.C["b1"] if bayer(x, y) < 0.25 - (y - N_HOR) * 0.001 else (L.C["b0"] if bayer(x, y) < 0.75 else L.C["d1"])
			var lv := 0.0
			var dm := absf(x - N_MOON.x) / (6.0 + (y - N_HOR) * 0.35)
			if dm < 1.0 and posmod(y + int(x * 0.2), 3) != 0:
				lv = 1.0 - dm
			if lv > 0.0 and bayer(x, y) < lv:
				c = L.C["cream"] if bayer(x + 1, y) < lv * 0.6 else L.C["b3"]
			elif posmod(y, 4) == 0 and hsh(x / 6, y, 3) < 0.18:
				c = L.shade(c, 1)
			img.set_pixel(x, y, c)

func n_spouts(img: Image) -> void:
	## todos os bueiros cospem água ao mesmo tempo, em fileira até o horizonte
	var z := 1.12
	while z < 14.0:
		for sg in [-1.0, 1.0]:
			var bx := n_x(sg * 0.985, z)
			var by := n_gy(z)
			var hgt := 34.0 / z
			var reach := 0.22 * N_KX / z
			var n := int(reach) + 3
			for i in n:
				var t := float(i) / n
				var px: float = bx - sg * reach * t
				var py := by - hgt * 4.0 * t * (1.0 - t)
				var r := maxf(0.6, 2.4 / z) * (1.0 + t)
				L.ellipse(img, px, py, r, r, "b3" if t < 0.6 else "white")
				if t > 0.3:
					for k in 3:
						P(img, int(px + (hsh(i, k, int(z * 10)) - 0.5) * 8.0 / z), int(py + hsh(k, i, 3) * 6.0 / z), "white")
			L.ellipse_dither(img, bx - sg * 2.0 / z, by - 1, 5.0 / z + 1, 2.0 / z + 1, "white")
		z *= 1.18

func n_lamps(img: Image, lit: bool) -> void:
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
			if lit:
				warm(img, V(ax, yt + 4.0 / z), 3.0 / z, 70.0 / z, 0.7, 0.7)

func n_props(img: Image, green: bool, water: bool) -> void:
	# o semáforo perto, na calçada da esquerda, com o braço sobre a avenida
	var z := 1.08
	var px := int(n_x(-1.1, z))
	var py := int(n_gy(z))
	var top := int(n_y(84.0, z))
	L.R(img, px - 1, top, 3, py - top, "ink")
	L.R(img, px, top, 1, py - top, "g0")
	var ax := int(n_x(-0.62, z))
	L.R(img, px, top, ax - px, 3, "ink")
	L.R(img, ax - 4, top + 2, 9, 22, "ink")
	L.R(img, ax - 3, top + 3, 7, 20, "d2")
	for i in 3:
		var on := (i == 1 and not green) or (i == 2 and green)
		var c: String = ["r1", "y0", "gr1"][i]
		if on:
			c = ["r3", "y1", "gr3"][i]
		L.ellipse(img, ax + 0.5, top + 6.5 + i * 6, 2.0, 2.0, c)
	glow(img, V(ax, top + 12 + (6 if green else 0)), 2.0, 18.0, 0.8)
	# o pórtico com a placa ZONA PORTUÁRIA 38 KM
	z = 1.6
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
	if water:
		return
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
	L.R(img, bx0 + 3, by0 + 1, bx1 - bx0 - 6, 2, "y0")
	for hx in [bx0 + 2, bx1 - 4]:
		L.R(img, hx, by1 - 8, 2, 2, "y2")
		glow(img, V(hx + 1, by1 - 7), 1.0, 9.0, 0.8, 1.6)
	# cones tombados ao lado do sulco
	for cz in [1.5, 2.4, 3.6]:
		var cx := int(n_x(0.42, cz))
		var cy := int(n_gy(cz))
		var s := maxi(2, int(6.0 / cz))
		L.trap(img, cy - s, cy, cx, cx, cx - s - 2, cx + 1, "ink")
		L.trap(img, cy - s + 1, cy - 1, cx, cx, cx - s, cx, "r2")
		P(img, cx - s / 2, cy - s / 2, "white")

func n_people(img: Image) -> void:
	## a vizinhança nas calçadas (de pijama, de chinelo), menor de longe
	for p in [[-1.15, 1.35, 1], [-1.2, 1.5, 0], [-1.1, 1.9, 2], [-1.18, 2.5, 0], [-1.12, 3.1, 1],
			[1.12, 1.25, 0], [1.2, 1.4, 1], [1.15, 2.0, 0], [1.1, 2.7, 2], [1.2, 3.4, 0]]:
		var z: float = p[1]
		person(img, int(n_x(p[0], z)), int(n_gy(z)), int(26.0 / z), ["b1", "r1", "gr1", "p1", "cream"][int(z * 10) % 5], "y0", p[2])

func n_street(water: bool) -> Image:
	var img: Image = L.blank(640, 360)
	n_sky(img, N_MOON, int(N_HOR) + 2)
	n_far_city(img)
	n_facades(img)
	n_ground(img, water)
	if water:
		n_water(img)
	n_lamps(img, true)
	n_props(img, water, water)
	if not water:
		n_people(img)
	if water:
		n_spouts(img)
	return img

# ------------------------------------------------------------------ o navio de lado (camada própria)
func n_rail_top(x: int) -> int:
	var t := N_RAIL
	if x > 500:
		t -= int(pow(x - 500, 2) * 0.0011)
	if x < 70:
		t -= 10
	return t

func n_ship(state: String) -> Image:
	## state: parado, rio, navegando
	var img: Image = L.blank(640, 360)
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
			if state != "parado" and hsh(x / 5, y / 2, 72) < 0.04:
				c = "b1"
			P(img, x, y, c)
	# amurada de lá (face de dentro): tábuas horizontais, borda de cima clara da lua, embornais
	for x in 640:
		var top := n_rail_top(x)
		for y in range(top, N_DECK):
			var t := float(y - top) / float(N_DECK - top)
			var c := rampc(["ink", "br0", "br1"], 1.7 - t * 1.1, x, y)
			if posmod(y - top, 5) == 4:
				c = "br0"
			if posmod(x, 64) < 4 and y > top + 4:
				c = rampc(["br1", "br2"], 0.8, x, y)
			P(img, x, y, c)
		P(img, x, top - 2, "ink")
		P(img, x, top - 1, "y0" if x > 300 else "br3")
		P(img, x, top, "br2")
		if posmod(x, 48) < 6 and posmod(x, 48) > 1:
			P(img, x, N_DECK - 2, "ink")
			P(img, x, N_DECK - 1, "ink")
	# o tombadilho da esquerda com o timão
	var wc := V(112, 200)
	L.R(img, 109, 206, 7, 34, "ink")
	L.R(img, 110, 206, 5, 34, "br1")
	L.ring(img, wc.x, wc.y, 14.0, 14.0, 2.0, "ink")
	L.ring(img, wc.x, wc.y, 13.0, 13.0, 1.0, "br2")
	for k in 8:
		var a := k * TAU / 8.0 + 0.2
		curve(img, [wc, wc + V(cos(a), sin(a)) * 18.0], "br1")
		P(img, int(wc.x + cos(a) * 18.0), int(wc.y + sin(a) * 18.0), "br3")
	L.ellipse(img, wc.x, wc.y, 3.0, 3.0, "y0")
	# o cabrestante atrás do ringue (as cordas de trás dão volta nele)
	var cx := 320
	L.R(img, cx - 14, 234, 28, 20, "ink")
	for yy in range(235, 253):
		for xx in range(cx - 13, cx + 13):
			P(img, xx, yy, rampc(["br0", "br1", "br2", "br3"], 2.2 - absf(xx - cx + 4) * 0.15, xx, yy))
	L.R(img, cx - 16, 233, 32, 3, "br0")
	L.R(img, cx - 16, 233, 32, 1, "br3")
	for k in 4:
		L.R(img, cx - 30 + k * 18, 230, 6, 2, "br1")
	L.R(img, cx - 34, 231, 68, 1, "br2")
	for yy in range(238, 252, 3):
		L.R(img, cx - 13, yy, 26, 1, "br3")
	# mastros: pé com o pin-rail de malaguetas, cintas de ferro, vergas braceadas com a vela enrolada
	for mi in 2:
		var mx: int = N_MAST[mi]
		var foot := 304
		for yy in range(46, foot):
			var w := 5 if yy < 150 else 6
			L.R(img, mx - w - 1, yy, w * 2 + 2, 1, "ink")
			L.R(img, mx - w, yy, w * 2, 1, "br1")
			P(img, mx - w, yy, "br3")
			P(img, mx - w + 1, yy, "br2")
			P(img, mx + w - 1, yy, "br0")
			if posmod(yy, 34) == 0:
				L.R(img, mx - w - 1, yy, w * 2 + 2, 2, "st1")
		L.R(img, mx - 18, foot - 18, 36, 3, "ink")
		L.R(img, mx - 17, foot - 18, 34, 1, "br3")
		for k in 6:
			L.R(img, mx - 15 + k * 6, foot - 23, 2, 6, "br2")
			P(img, mx - 15 + k * 6, foot - 23, "y0")
		for k in [-16, 15]:
			L.R(img, mx + k, foot - 15, 2, 15, "br0")
		L.ellipse(img, mx + 0.5, foot + 1.5, 20.0, 3.0, "ink")
		for v in [[78, 46], [138, 56]]:
			var vy: int = v[0]
			var hl: int = v[1]
			var a := V(mx - hl * 0.7, vy + 12)
			var b := V(mx + hl * 0.7, vy - 12)
			cap(img, a + V(0, 2), b + V(0, 2), 4.5, "ink")
			for i in 30:
				var p := a.lerp(b, i / 29.0) + V(0, 3)
				L.ellipse(img, p.x, p.y, 2.5, 2.5, "g3" if i % 7 else "br0")
				P(img, int(p.x), int(p.y) - 1, "cream")
			cap(img, a, b, 1.2, "br2")
			curve(img, [V(mx, 50), a], "br0")
			curve(img, [V(mx, 50), b], "br0")
		# enxárcias até a amurada de lá, com os enfrechates
		for sg in [-1, 1]:
			var ft := []
			var tp := []
			for k in 3:
				var fx: int = mx + sg * (14 + k * 9)
				ft.append(V(fx, n_rail_top(clampi(fx, 0, 639)) - 1))
				tp.append(V(mx + sg * 4, 58 + k * 4))
			for k in 3:
				curve(img, [tp[k], ft[k]], "br0")
			for t in range(2, 24):
				var tt := float(t) / 24.0
				curve(img, [(tp[0] as Vector2).lerp(ft[0], tt), (tp[2] as Vector2).lerp(ft[2], tt)], "br0")
	# a bandeira do capitão no topo do mastro grande: âncora com ponto de interrogação
	var fl := V(56, 50)
	for yy in 15:
		for xx in 26:
			var wv := int(round(sin(xx * 0.35) * 1.5))
			var c := "cream" if xx < 25 else "ink"
			if yy == 0 or yy == 14:
				c = "ink"
			P(img, int(fl.x) + xx, int(fl.y) + yy + wv, c)
	pmap(img, int(fl.x) + 4, int(fl.y) + 3, [
		"..#.....###.",
		".###...#...#",
		"..#........#",
		"..#.......#.",
		"#.#.#....#..",
		".###.....#..",
		"..#.........",
		".........#..",
	], {"#": "ink"})
	# o cabo entre os 2 mastros e os 3 lampiões do ringue
	var st_a := V(N_MAST[0] + 6, 100)
	var st_b := V(N_MAST[1] - 6, 100)
	rope(img, st_a, st_b, 16.0, "ink")
	for lx in [200, 320, 440]:
		var t: float = (lx - st_a.x) / (st_b.x - st_a.x)
		var sy: float = 100.0 + 16.0 * 4.0 * t * (1.0 - t)
		curve(img, [V(lx, sy), V(lx, 126)], "ink")
		lampiao(img, lx, 126)
	# cabos de reforço: do topo dos postes da frente do ringue até os mastros (fora do chão livre)
	curve(img, [V(N_MAST[0] + 6, 190), V(XL_B, CANVAS_BOT - POST_H - 2)], "br1")
	curve(img, [V(N_MAST[1] - 6, 190), V(XR_B, CANVAS_BOT - POST_H - 2)], "br1")
	# o pombo no corrimão
	pombo(img, 470, n_rail_top(470) - 2)
	# a corrente da âncora: do cabrestante para o escovém da proa
	for k in 40:
		var p := V(334, 246).lerp(V(624, n_rail_top(624) + 6), k / 39.0) + V(0, sin(k / 39.0 * PI) * 8.0)
		L.ellipse(img, p.x, p.y, 1.5, 1.0, "st1" if k % 2 else "st0")
	barril(img, 92, 268)
	rolo(img, 128, 256)
	caixote(img, 566, 268)
	barril(img, 612, 300)
	if state != "parado":
		var rng := RandomNumberGenerator.new()
		rng.seed = 8 if state == "rio" else 9
		for i in 160:
			var x := rng.randi_range(0, 639)
			var y := n_rail_top(x) - rng.randi_range(1, 14)
			P(img, x, y, "white" if i % 3 == 0 else "b3")
		for y in range(N_DECK + 2, 300):
			for x in 640:
				if hsh(x / 9, y / 3, 81) < 0.08 and (x + y) % 2 == 0:
					P(img, x, y, "b1")
	return img

func pombo(img: Image, x: int, feet: int) -> void:
	## pombo de praça (o "papagaio" do capitão), de lado, olhando para a esquerda
	pmap(img, x - 5, feet - 7, [
		".gg.....",
		"gwdg....",
		"ygg.....",
		".gsgggg.",
		".gsssgdd",
		"..gggg..",
		"...r.r..",
	], {"g": "g2", "w": "white", "d": "d2", "y": "y0", "s": "g3", "r": "r2"})
	P(img, x - 4, feet - 6, "ink")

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

func n_front(state: String) -> Image:
	var img: Image = L.blank(640, 360)
	# a amurada de cá aparece só nos cantos (o convés se abre para o ringue)
	for side in [-1, 1]:
		for x in 640:
			var d := (138 - x) if side < 0 else (x - 502)
			if d <= 0:
				continue
			var top := 360 - int(minf(d, 120) * 0.22)
			for y in range(top, 360):
				var c := rampc(["ink", "br0", "br1"], 1.6 - float(y - top) * 0.1, x, y)
				P(img, x, y, c)
			P(img, x, top, "br3")
			P(img, x, top - 1, "ink")
	rolo(img, 30, 352)
	barril(img, 62, 360)
	for k in 12:
		L.ellipse(img, 560 + k * 4, 350 - (k % 2), 2.0, 1.4, "st1" if k % 2 else "st0")
	barril(img, 604, 362)
	if state != "parado":
		var rng := RandomNumberGenerator.new()
		rng.seed = 31
		for i in 220:
			var x := rng.randi_range(0, 136) if i % 2 == 0 else rng.randi_range(504, 639)
			var y := rng.randi_range(320, 359)
			if img.get_pixel(x, y).a == 0.0:
				P(img, x, y, "white" if i % 4 == 0 else "b3")
	return img

func n_light(img: Image) -> void:
	for lx in [200, 320, 440]:
		warm(img, V(lx, 132), 8.0, 90.0, 0.55, 1.0)
	warm(img, V(320, 300), 60.0, 200.0, 0.4, 2.4)
	glow(img, V(320, 300), 30.0, 160.0, 0.5, 2.4, func(x, y): return in_canvas(x, y))
	dark(img, V(320, 250), 280.0, 430.0, 0.6, 1.3)

# ------------------------------------------------------------------ navegando: o loop das fachadas
const LOOP_W := 1280
const LOOP_BASE := 198

func n_loop() -> Image:
	## camada FUNDO (anda): fachadas da Avenida do Rio de frente, alagadas até a soleira, em loop de 1280 px
	var img: Image = L.blank(LOOP_W, 360)
	var B := LOOP_BASE
	facade(img, 0, 120, 92, B, ["d1", "d2", "g0"], 31, 4, {"balcony": true, "lit": 0.6, "cols": 5})
	facade(img, 120, 150, 112, B, ["b0", "b1", "b2"], 32, 2, {"lit": 0.7, "cols": 6, "shop": 40})
	loop_shop(img, 126, 138, B, "PADARIA", ["r2", "cream"], true)
	facade(img, 270, 110, 70, B, ["br0", "br1", "br2"], 33, 5, {"balcony": true, "lit": 0.55, "cols": 4})
	facade(img, 380, 140, 118, B, ["gr0", "gr1", "gr2"], 34, 2, {"lit": 0.6, "cols": 5, "shop": 40})
	loop_shop(img, 386, 128, B, "BOTECO", ["y0", "gr1"], false)
	person(img, 398, B - 3, 16, "cream", "y1", 1)
	person(img, 412, B - 3, 15, "b1", "y1", 0, 2)
	facade(img, 520, 130, 60, B, ["d1", "br0", "br1"], 35, 6, {"balcony": true, "lit": 0.6, "cols": 5})
	facade(img, 650, 150, 104, B, ["d1", "d2", "g0"], 36, 2, {"lit": 0.0, "cols": 3, "shop": 48})
	garagem(img, 650, B)
	facade(img, 800, 120, 84, B, ["br0", "br1", "br2"], 37, 4, {"balcony": true, "lit": 0.6, "cols": 5})
	facade(img, 920, 140, 128, B, ["b0", "b1", "b2"], 38, 2, {"balcony": true, "lit": 0.65, "cols": 5})
	facade(img, 1060, 110, 76, B, ["gr0", "gr1", "gr2"], 39, 4, {"balcony": true, "lit": 0.55, "cols": 4})
	facade(img, 1170, 110, 100, B, ["d1", "br0", "br1"], 40, 3, {"balcony": true, "lit": 0.6, "cols": 4})
	for lx in [110, 370, 640, 910, 1160]:
		L.R(img, lx - 1, B - 64, 3, 64, "ink")
		L.R(img, lx, B - 64, 1, 64, "g1")
		L.line(img, lx, B - 64, lx + 12, B - 66, "ink")
		L.R(img, lx + 8, B - 68, 9, 3, "ink")
		L.R(img, lx + 9, B - 67, 7, 2, "y1")
		warm(img, V(lx + 12, B - 50), 6.0, 46.0, 0.7, 0.8)
	var ref: Image = img.duplicate()
	for y in range(B, 240):
		for x in LOOP_W:
			var sy := 2 * B - y + int(sin(x * 0.21 + y * 1.3) * 1.5)
			var sx := posmod(x + int(round(sin(y * 0.8) * 2.0)), LOOP_W)
			var c: Color = ref.get_pixel(sx, clampi(sy, 46, 359))
			if c.a == 0.0:
				c = L.C["b0"]
			c = L.shade(c, -1)
			if posmod(y, 3) == 0 and hsh(x / 7, y, 5) < 0.15:
				c = L.C["b2"]
			img.set_pixel(x, y, c)
	for x in LOOP_W:
		P(img, x, B, "b2" if x % 3 else "white")
	return img

func loop_shop(img: Image, x: int, w: int, base: int, nome: String, aw: Array, bread: bool) -> void:
	L.R(img, x, base - 30, w, 30, "ink")
	for yy in range(base - 29, base):
		for xx in range(x + 1, x + w - 1):
			P(img, xx, yy, rampc(["y0", "y1", "y2"], 1.4 - (yy - (base - 29)) * 0.035, xx, yy))
	if bread:
		for sy in [base - 22, base - 14]:
			L.R(img, x + 4, sy, w - 8, 1, "br1")
			for bx in range(x + 6, x + w - 6, 5):
				L.R(img, bx, sy - 2, 3, 2, "br3")
	else:
		L.R(img, x + 6, base - 14, w - 12, 6, "br1")
		L.R(img, x + 6, base - 14, w - 12, 1, "br3")
		for bx in range(x + 10, x + w - 10, 9):
			L.R(img, bx, base - 22, 2, 7, ["gr2", "br2", "cream"][bx % 3])
		for k in 3:
			L.R(img, x + w - 24, base - 8 - k * 3, 14, 2, "st2")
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

func garagem(img: Image, x: int, base: int) -> void:
	## a garagem da escola: portão de enrolar meio aberto (luz lá dentro), o saco pendurado, a placa pintada à mão, e na
	## janela de cima a SILHUETA DE MARCAÇÃO do Osmar, de caneca, sem se mexer
	L.R(img, x + 20, base - 44, 110, 44, "ink")
	for yy in range(base - 43, base - 24):
		L.R(img, x + 21, yy, 108, 1, "st1" if yy % 2 else "st2")
	for yy in range(base - 24, base):
		for xx in range(x + 21, x + 129):
			P(img, xx, yy, rampc(["br1", "y0", "y1"], 1.6 - (yy - (base - 24)) * 0.03, xx, yy))
	L.R(img, x + 40, base - 24, 1, 10, "ink")
	L.R(img, x + 37, base - 14, 7, 10, "r1")
	L.R(img, x + 21, base - 5, 108, 5, "b1")
	for xx in range(x + 21, x + 129, 2):
		P(img, xx, base - 5, "b3")
	L.R(img, x + 44, base - 58, 62, 12, "ink")
	L.R(img, x + 45, base - 57, 60, 10, "cream")
	L.text_center(img, "GARAGEM", x + 75, base - 55, "r1", 1)
	var wx := x + 60
	var wy := base - 92
	L.R(img, wx - 1, wy - 1, 32, 24, "ink")
	L.R(img, wx, wy, 30, 22, "y1")
	L.R(img, wx, wy, 30, 2, "y2")
	L.ellipse(img, wx + 14.5, wy + 8.5, 4.0, 4.5, "d1")
	L.R(img, wx + 6, wy + 13, 18, 9, "d1")
	L.R(img, wx + 22, wy + 13, 5, 5, "cream")
	L.R(img, wx + 21, wy + 14, 1, 3, "cream")
	L.R(img, wx - 3, wy + 22, 36, 2, "g2")
	L.R(img, wx + 14, wy, 1, 22, "ink")
	glow(img, V(wx + 15, wy + 11), 14.0, 34.0, 0.5, 1.0)

func n_viaduto(img: Image, x0: int) -> void:
	## camada VIADUTO (passa por cima, mais rápida que as fachadas): tabuleiro de concreto, vigas, luz de sódio embaixo,
	## pilar dentro da água atrás do navio. Escurece o que fica embaixo.
	for y in range(46, 220):
		for x in range(maxi(0, x0), 640):
			if y < 92 or (x > x0 + 50 and x < x0 + 80):
				shd(img, x, y, -1)
	L.R(img, x0, 46, 640 - x0, 30, "ink")
	for y in range(46, 74):
		for x in range(x0 + 1, 640):
			P(img, x, y, rampc(["d1", "d2", "g0"], 1.0 + (0.6 if y > 68 else 0.0), x, y))
	L.R(img, x0, 74, 640 - x0, 2, "g1")
	L.R(img, x0, 76, 640 - x0, 4, "ink")
	for bx in range(x0 + 12, 640, 26):
		L.R(img, bx, 76, 6, 10, "ink")
		L.R(img, bx + 1, 76, 4, 9, "d2")
	L.R(img, x0 + 50, 80, 30, 140, "ink")
	for y in range(80, 220):
		for x in range(x0 + 51, x0 + 79):
			P(img, x, y, rampc(["d1", "d2", "g0"], 1.6 - (x - x0 - 51) * 0.05, x, y))
	for lx in [x0 + 30, x0 + 110, x0 + 190]:
		L.R(img, lx, 80, 8, 3, "y1")
		warm(img, V(lx + 4, 110), 6.0, 50.0, 0.6, 0.7)

func n_sail_bg(off: int, viad: int) -> Image:
	var img: Image = L.blank(640, 360)
	n_sky(img, V(510, 86), 196)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1301
	var x := -posmod(int(off * 0.3), 400) - 40
	while x < 640:
		var w := rng.randi_range(18, 40)
		var top := rng.randi_range(92, 150)
		L.R(img, x, top, w, 196 - top, "ink")
		for yy in range(top + 1, 196):
			for xx in range(x + 1, x + w - 1):
				P(img, xx, yy, rampc(["ink", "d1", "b0"], 1.1, xx, yy))
		for wy in range(top + 4, 190, 5):
			for wx in range(x + 3, x + w - 3, 4):
				if rng.randf() < 0.16:
					L.R(img, wx, wy, 2, 2, "y0")
		x += w + rng.randi_range(-3, 5)
	var loop: Image = n_loop()
	var s := posmod(off, LOOP_W)
	for xx in 640:
		var sx := (s + xx) % LOOP_W
		for yy in range(46, 240):
			var c: Color = loop.get_pixel(sx, yy)
			if c.a > 0.0:
				img.set_pixel(xx, yy, c)
	if viad >= 0:
		n_viaduto(img, viad)
	return img

var LOOP_IMG: Image

func cena_a() -> void:
	var ropes: Image = L.blank(640, 360)
	var bg: Image = n_street(false)
	blit(bg, n_ship("parado"), 0, 0)
	n_ring(bg, ropes)
	n_light(bg)
	hud(bg)
	var fr: Image = n_front("parado")
	checks("A1 parado", bg, ropes, fr)
	SCN["a1"] = compose(bg, ropes, fr, "guarda")
	var w: Image = rotate_img(n_street(true), deg_to_rad(3.0), V(320, 300))
	blit(w, n_ship("rio"), 0, 0)
	var r2: Image = L.blank(640, 360)
	n_ring(w, r2)
	n_light(w)
	hud(w)
	var fr2: Image = n_front("rio")
	checks("A2 rio", w, r2, fr2)
	SCN["a2"] = compose(w, r2, fr2, "golpe")
	var nb: Image = n_sail_bg(560, 380)
	blit(nb, n_ship("navegando"), 0, 0)
	var r3: Image = L.blank(640, 360)
	n_ring(nb, r3)
	n_light(nb)
	hud(nb)
	checks("A3 navegando", nb, r3, fr2)
	SCN["a3"] = compose(nb, r3, fr2, "guarda")
	var nb2: Image = n_sail_bg(0, -1)
	blit(nb2, n_ship("navegando"), 0, 0)
	var r4: Image = L.blank(640, 360)
	n_ring(nb2, r4)
	n_light(nb2)
	hud(nb2)
	SCN["a3b"] = compose(nb2, r4, fr2, "guarda")
	SCN["a_loop"] = n_loop().get_region(Rect2i(0, 40, LOOP_W, 200))


# ================================================================== PRANCHA
func titulo(im: Image, s: String, x: int, y: int) -> void:
	L.text(im, s, x, y, "y1", 2, "ink")

func sub(im: Image, s: String, x: int, y: int) -> void:
	L.text(im, s, x, y, "y0", 1)

func nota(im: Image, s: String, x: int, y: int) -> void:
	L.text(im, s, x, y, "g3", 1)

func pair(im: Image, y: int, ka: String, la: String, kb: String, lb: String) -> int:
	var X2 := 14 + 640 + 16
	sub(im, la, 14, y)
	sub(im, lb, X2, y)
	if SCN.has(ka):
		blit(im, SCN[ka], 14, y + 12)
	if SCN.has(kb):
		blit(im, SCN[kb], X2, y + 12)
	return y + 12 + 360 + 10

func crop2(im: Image, y: int, ka: String, ra: Rect2i, la: String, kb: String, rb: Rect2i, lb: String) -> int:
	var X2 := 14 + 640 + 16
	sub(im, la, 14, y)
	sub(im, lb, X2, y)
	if SCN.has(ka):
		blit(im, scaled((SCN[ka] as Image).get_region(ra), 2), 14, y + 12)
	if SCN.has(kb):
		blit(im, scaled((SCN[kb] as Image).get_region(rb), 2), X2, y + 12)
	return y + 12 + 360 + 10

func notas(im: Image, y: int, ls: Array) -> int:
	for i in ls.size():
		nota(im, ls[i], 14, y + i * 11)
	return y + ls.size() * 11 + 14

func prancha() -> void:
	var W := 1324
	var im: Image = L.blank(W, 6000)
	im.fill(L.C.d1)
	titulo(im, "10C - CAPITÃO NAUFRÁGIO: CENAS E ARENAS (MOCKUP, 2 PROPOSTAS)", 14, 10)
	nota(im, "GERADO POR CÓDIGO (tools/art/make_arte_fase10c.gd), SÓ A PALETA DE 45, SEM ALFA PARCIAL NEM MODULATE, NADA GRAVADO EM ASSETS. CONTRATO DAS ARENAS: HUD Y 0..45 INK, MEIO LIVRE,", 14, 32)
	nota(im, "CORDAS NA MESMA GEOMETRIA DA 10A (0 PX NO CHÃO 200..440), PÚBLICO DA FRENTE 0 PX EM 138..502. O LUTADOR É O SPRITE DO JOGO; O NAUFRÁGIO (COM O POMBO) É SILHUETA DE MARCAÇÃO.", 14, 42)
	var y := 62
	titulo(im, "A - A AVENIDA VIRA RIO (SEGUE O CONCEITO DO DESIGNER, RECOMENDADA)", 14, y)
	y += 24
	y = pair(im, y, "a1", "A1. ARENA PARADA: O CONVÉS DE LADO, A AVENIDA ATÉ O HORIZONTE POR CIMA DA AMURADA", "a2", "A2. O MOMENTO: OS BUEIROS CUSPEM ÁGUA ATÉ O HORIZONTE, A AVENIDA VIRA RIO, O NAVIO BOIA")
	y = pair(im, y, "a3", "A3. NAVEGANDO (A ARENA DA LUTA): AS FACHADAS PASSAM; O VIADUTO PASSANDO POR CIMA", "a3b", "A3. NAVEGANDO, OUTRO PONTO DO LOOP: PADARIA E BOTECO (O CÉU E A LUA FICAM PARADOS)")
	y = crop2(im, y, "a2", Rect2i(160, 46, 320, 180), "A2 EM 2X: A FILEIRA DE BUEIROS, O CAMINHO DA LUA NA ÁGUA, O PÓRTICO", "a3", Rect2i(0, 60, 320, 180), "A3 EM 2X: O MASTRO COM A BANDEIRA (ÂNCORA COM ?), O TIMÃO, O CABO DOS LAMPIÕES")
	sub(im, "CAMADA FUNDO DO A3 (LOOP DE 1280 PX, 1X): GARAGEM COM O OSMAR NA JANELA (MARCAÇÃO), PADARIA, BOTECO, A ÁGUA COM O REFLEXO", 14, y)
	y += 12
	if SCN.has("a_loop"):
		blit(im, SCN["a_loop"], 14, y)
	y += 210
	y = notas(im, y, [
		"A1: FRENTE: OS CANTOS DA AMURADA DE CÁ, BARRIL, ROLO, A CORRENTE. MEIO: O CONVÉS DE TÁBUA, O RINGUE ENTRE OS 2 MASTROS (LONA DE VELA COM A ROSA DOS VENTOS),",
		"   OS POSTES DO RINGUE SÃO CABEÇOS AMARRADOS, AS CORDAS DE TRÁS DÃO VOLTA NO CABRESTANTE, CABOS DE REFORÇO DOS POSTES DA FRENTE AOS MASTROS, 3 LAMPIÕES NO CABO ENTRE OS MASTROS,",
		"   O TIMÃO NO TOMBADILHO, O POMBO NO CORRIMÃO. FUNDO: O NAVIO ESTÁ ATRAVESSADO, ENTÃO O COSTADO OLHA PARA A AVENIDA: O SULCO RETO VINDO DO HORIZONTE ATÉ A QUILHA,",
		"   A FAIXA DE PEDESTRE ENTRANDO POR BAIXO DO CASCO, O SEMÁFORO PISCANDO AMARELO, O ÔNIBUS PARADO, CONES TOMBADOS, O PÓRTICO ZONA PORTUÁRIA 38 KM, A FILEIRA DE BUEIROS. LONGE: A CIDADE, A CAIXA-D'ÁGUA, A LUA.",
		"A2: O SEMÁFORO FICA VERDE, OS BUEIROS DOS DOIS LADOS CUSPEM EM FILEIRA ATÉ O HORIZONTE (ESCALA DE MAR: A AVENIDA INTEIRA), A ÁGUA ESPELHA A CIDADE E A LUA, O MUNDO INCLINA 3 GRAUS",
		"   (O NAVIO BOIOU), RESPINGO NA AMURADA E ÁGUA EMPOÇADA NO CONVÉS. FALTA DESENHAR (ANIMAÇÃO): AS AMARRAS NOS POSTES ESTOURANDO UMA A UMA E A VIRADA DE 90 GRAUS PARA SEGUIR PELA AVENIDA.",
		"A3: CAMADAS (DE TRÁS PARA A FRENTE): CÉU E LUA PARADOS / CIDADE LONGE A 0,3X / FACHADAS + ÁGUA A 1X (LOOP 1280) / VIADUTO A 1,5X, DE VEZ EM QUANDO / NAVIO E RINGUE PARADOS.",
		"   NADA SOLTO: OS POSTES ESTÃO NA CALÇADA SUBMERSA, A ÁGUA ENTRA PELAS PORTAS, O PILAR DO VIADUTO ESTÁ NA ÁGUA, AS LUZES SÃO DOS POSTES, DAS LOJAS E DOS LAMPIÕES DO NAVIO.",
	])
	titulo(im, "B - DE FRENTE PARA A PROA (ALTERNATIVA): AS VELAS ABREM E O NAVIO ADERNA", 14, y)
	y += 24
	y = pair(im, y, "b_arena", "B1. ARENA: O CONVÉS VISTO DA POPA, A PROA ENFIADA NO TOLDO DA PADARIA, O TRÂNSITO PARADO", "b_momento", "B2. O MOMENTO: AS VELAS CAEM E ENCHEM COM O VENTO DA AVENIDA, A CIDADE INCLINA 6 GRAUS")
	y = notas(im, y, [
		"B: O RINGUE NO CONVÉS COM O MASTRO GRANDE ATRÁS, AS ENXÁRCIAS ATÉ AS AMURADAS, O CASTELO DE PROA COM AS ESCOTILHAS ACESAS E O SINO, O GURUPÉS RASGANDO O TOLDO DA PADARIA.",
		"   DOS DOIS LADOS DA AMURADA A AVENIDA PARADA (ÔNIBUS COM GENTE NO TETO, CARRO, CAMINHÃO DE MUDANÇA), A CALÇADA DE LÁ COM A VIZINHANÇA, PRÉDIOS COM GENTE NAS SACADAS.",
		"   MOMENTO EM ESCALA DE CÉU: AS 2 VELAS OCUPAM O CÉU, A LUA ACENDE O PANO POR TRÁS, A ÂNCORA PINTADA, JORNAIS VOANDO. NÃO MOSTRA O NAVIO ANDANDO (POR ISSO FICA COMO ALTERNATIVA).",
	])
	if SCN.has("c1"):
		titulo(im, "C - O PORTO VELHO NO FIM DA TARDE (ALTERNATIVA): O NAVIO CHEGA DE VERDADE", 14, y)
		y += 24
		y = pair(im, y, "c1", "C1. ARENA: O RINGUE NO PÍER, O NAVIO ENTRANDO NA BAÍA COM O SOL BAIXO, O FAROL", "c2", "C2. O MOMENTO: A PROA PASSA ATRÁS DO PÍER, A ONDA DO CASCO LAVA AS TÁBUAS")
		y = notas(im, y, SCN.get("c_notas", []))
	y = notas(im, y, [
		"AINDA PEDE ARTISTA HUMANO: O NAUFRÁGIO E O POMBO (SÃO DO ARTISTA DE PERSONAGENS), O OSMAR NA JANELA, A ÁGUA DOS BUEIROS ANIMADA, A VELA CAINDO COMO LENÇOL, OS PRÉDIOS EM",
		"PERSPECTIVA COM MAIS VARIEDADE (AQUI SÃO FAIXAS GERADAS), A BANDEIRA DO CAPITÃO DE PERTO E OS LETREIROS [ROT] (PADARIA, BOTECO, GARAGEM, ZONA PORTUÁRIA 38 KM SÃO PROVISÓRIOS).",
	])
	var out: Image = im.get_region(Rect2i(0, 0, W, y))
	out.save_png(MOCK + "fase10c_cenas.png")
	print("prancha: ", W, "x", y)
