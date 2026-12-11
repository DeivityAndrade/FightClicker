extends SceneTree
## Fase 10c1 (Diretor de Arte): ARTE FINAL (placeholder gerado por código) do chefe final O VISITANTE no campinho do
## Brejo F.C. (docs/fases/fase10c1-design.md §11, §17 e storyboard fase10c1-storyboard.md §1, §2.4, §3.3, §4.5).
## Base: a cena B aprovada (docs/arte/mockups/fase10b_cenas.png, gerador guardado no commit a1faa5d9).
## REGRA DESTA LUTA: O CENÁRIO NÃO ANDA. A arena tem 2 estados (acesa / escura) e as peças de luz são recortes ou
## sobreposições na posição exata, que só tocam com o relógio parado (entrada e ida embora).
## Tudo original, só a paleta de 45 (pixel_lib.gd), sem alfa parcial (luz = andar na rampa com pontilhado), sem modulate.
## Grava os PNGs em assets/sprites/ e os ids em tools/art/fase10c_pecas.json (o manifest NÃO é mexido aqui).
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
const SP := "assets/sprites/"
const CM := "chave_mundial/brejo/"
const HOR_B := 196
const CIRC_C := Vector2(320, 302)
const CIRC_RX := 214.0
const CIRC_RY := 44.0
const DISC_SKY := Vector2i(320, 76)    # o disco parado no alto durante a luta (abaixo da faixa do HUD)
const DISC_LOW := Vector2i(320, 122)   # o disco baixo, atrás do ringue (entrada E4 e ida embora V2)
const CAIXA := Vector2(500, 82)
const POSTES := [Vector2(484, 98), Vector2(454, 114), Vector2(424, 131), Vector2(458, 149), Vector2(506, 163), Vector2(552, 177)]
const NEIDE := Rect2i(566, 160, 36, 36)   # o sobrado da Dona Neide, perto do campo, à direita
const NEIDE_WIN := Rect2i(577, 169, 9, 8)
const POSTES_RECT := Rect2i(0, 46, 640, 152)
const REFL_RECT := Rect2i(0, 46, 640, 48)
const CIRC_RECT := Rect2i(100, 254, 440, 100)
const CONE_RECT := Rect2i(96, 84, 448, 268)

var R := ""
var OUT := ""
var MOCK := ""
var NO_ASSETS := false
var L
var CHECKS: Array = []
var META := {}
var F := {}
var HOUSES: Array = []
var WINDOWS: Array = []
var PEOPLE: Array = []
var PLAYER: Image
var VIS: Image
var VIS_REAL := false
var COMPOS := {}

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	R = args[0].replace("\\", "/").trim_suffix("/") + "/"
	NO_ASSETS = args.has("--no-assets")
	OUT = R + SP
	MOCK = R + "docs/arte/mockups/"
	L = load(R + "tools/art/pixel_lib.gd").new()
	PLAYER = load_png(R + SP + "fight/fight_player_idle_disc.png").get_region(Rect2i(0, 0, 112, 104))
	var vp := R + SP + "opponents/night_w4/night_w4_idle.png"
	if FileAccess.file_exists(vp):
		VIS = load_png(vp).get_region(Rect2i(0, 0, 128, 136))
		VIS_REAL = true
	else:
		VIS = visitante_marca()
	build_world()
	make_arena()
	make_luzes()
	make_disco()
	make_mascara()
	make_icons()
	make_trophies()
	make_comics()
	make_stamp()
	make_card()
	make_menu()
	paleta_check()
	if not NO_ASSETS:
		var f := FileAccess.open(R + "tools/art/fase10c_pecas.json", FileAccess.WRITE)
		f.store_string(JSON.stringify(META, "\t", true))
		f.close()
	prancha()
	for c in CHECKS:
		print(c)
	print("10c1: ", META.size(), " peças", " (não gravadas)" if NO_ASSETS else "")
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

func curve(img: Image, pts: Array, c) -> void:
	for i in pts.size() - 1:
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[i + 1]
		var n := int(maxf(absf(b.x - a.x), absf(b.y - a.y))) + 1
		for k in n + 1:
			var p := a.lerp(b, float(k) / n)
			P(img, int(round(p.x)), int(round(p.y)), c)

func ol(src: Image, c = "ink") -> Image:
	var out: Image = src.duplicate()
	for y in src.get_height():
		for x in src.get_width():
			if src.get_pixel(x, y).a > 0.0:
				continue
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var q: Vector2i = Vector2i(x, y) + d
				if q.x >= 0 and q.y >= 0 and q.x < src.get_width() and q.y < src.get_height() and src.get_pixel(q.x, q.y).a > 0.0:
					P(out, x, y, c)
					break
	return out

func vol_shade(src: Image) -> void:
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

func glow(img: Image, c: Vector2, r0: float, r1: float, k: float, ysq := 1.0) -> void:
	for y in range(maxi(46, int(c.y - r1 / ysq)), mini(img.get_height(), int(c.y + r1 / ysq) + 1)):
		for x in range(maxi(0, int(c.x - r1)), mini(img.get_width(), int(c.x + r1) + 1)):
			var d := Vector2(x - c.x, (y - c.y) * ysq).length()
			if d < r0 or d > r1:
				continue
			var t := 1.0 - (d - r0) / (r1 - r0)
			if bayer(x, y) < k * t:
				shd(img, x, y, 2 if t > 0.75 and bayer(x, y) < 0.5 else 1)

const GREEN_MAP := {"ink": "gr0", "d1": "gr0", "d2": "gr1", "g0": "gr1", "br0": "gr1", "gr0": "gr1", "gr1": "gr2", "st0": "gr1", "st1": "gr2"}
const BLUE_MAP := {"ink": "b0", "d1": "b0", "d2": "b1", "g0": "b1", "gr0": "b1", "gr1": "b2", "gr2": "b3", "br0": "b1", "br1": "b2", "st0": "b1", "st1": "b2", "b0": "b1", "b1": "b2", "b2": "b3", "y0": "y1", "br2": "br3"}

func beam_tint(img: Image, a: Vector2, b: Vector2, w0: float, w1: float, k: float, map: Dictionary, oy := 0) -> void:
	## facho colorido (verde dos refletores, azul do disco): troca as cores por um degrau da rampa do facho, em pontilhado
	var ax := b - a
	var ln := ax.length()
	var dir := ax / ln
	var nrm := Vector2(-dir.y, dir.x)
	for y in range(maxi(46, int(minf(a.y, b.y) - w1)), mini(360, int(maxf(a.y, b.y) + w1))):
		var iy := y - oy
		if iy < 0 or iy >= img.get_height():
			continue
		for x in range(maxi(0, int(minf(a.x, b.x) - w1)), mini(640, int(maxf(a.x, b.x) + w1))):
			var v := Vector2(x, y) - a
			var t := v.dot(dir) / ln
			if t < 0.0 or t > 1.0:
				continue
			var d := absf(v.dot(nrm)) / lerpf(w0, w1, t)
			if d < 1.0 and bayer(x, y) < k * (1.0 - d) * (1.0 - t * 0.4):
				var c: Color = img.get_pixel(x, iy)
				if c.a == 0.0:
					continue
				if y < HOR_B and y >= int(hill(x)) and c != L.C.ink:
					continue
				for key in map:
					if c == L.C[key]:
						P(img, x, iy, map[key])
						break

func stars(img: Image, seed_: int, y0: int, y1: int, n: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	for i in n:
		var x := rng.randi_range(0, 639)
		var y := rng.randi_range(y0, y1)
		P(img, x, y, "white" if i % 9 == 0 else ("g3" if i % 3 == 0 else "g1"))
		if i % 23 == 0:
			for d in [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]:
				P(img, x + d.x, y + d.y, "g1")

func cat_stamp(img: Image, x: int, y: int, c := "r2") -> void:
	pmap(img, x, y, ["#...#", "##.##", "#####", "#.#.#", ".###."], {"#": c})

func diff_overlay(a: Image, base: Image, r: Rect2i) -> Image:
	## o que mudou de base para a, só na área r (o resto transparente): peça que encaixa por cima sem alfa parcial
	var o: Image = L.blank(r.size.x, r.size.y)
	for y in r.size.y:
		for x in r.size.x:
			var ca := a.get_pixel(r.position.x + x, r.position.y + y)
			if ca != base.get_pixel(r.position.x + x, r.position.y + y):
				o.set_pixel(x, y, ca)
	return o

func check_hud(img: Image, nome: String) -> void:
	var bad := 0
	for y in 46:
		for x in 640:
			if not img.get_pixel(x, y).is_equal_approx(L.C.ink):
				bad += 1
	CHECKS.append("%s: faixa do HUD (y 0..45) px fora do ink = %d" % [nome, bad])

func check_clear(im: Image, x0: int, x1: int, nome: String) -> void:
	var bad := 0
	for y in im.get_height():
		for x in range(x0, x1 + 1):
			if im.get_pixel(x, y).a > 0.0:
				bad += 1
	CHECKS.append("%s: px no meio livre (x %d..%d) = %d" % [nome, x0, x1, bad])

# ================================================================== 1. O MUNDO (casas, janelas e o público fixos)
func hill(x: float) -> float:
	return 196.0 - 112.0 * exp(-pow((x - 500.0) / 150.0, 2.0)) - 34.0 * exp(-pow((x - 90.0) / 110.0, 2.0))

func onda(p: Vector2) -> int:
	## a onda dos postes sai da caixa-d'água: a janela apaga junto com o último poste mais perto da caixa do que ela
	var d := p.distance_to(CAIXA)
	var idx := 0
	for i in POSTES.size():
		if (POSTES[i] as Vector2).distance_to(CAIXA) <= d + 4.0:
			idx = i
	return idx

func build_world() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242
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
				var laje := rng.randf() < 0.25
				if not Rect2i(xi, yi, w, h).intersects(NEIDE.grow(3)):
					HOUSES.append({"x": xi, "y": yi, "w": w, "h": h, "wall": wall, "laje": laje})
					for wx in range(xi + 2, xi + w - 2, 4):
						var lit := hsh(wx, yi, 5) < 0.6
						WINDOWS.append({"p": Vector2i(wx, yi + 3), "lit": lit, "wave": onda(Vector2(wx, yi + 3))})
			y += rng.randi_range(9, 13)
	# o bairro de pijama na arquibancada: o mesmo povo nos 2 estados (muda só a pose)
	var rp := RandomNumberGenerator.new()
	rp.seed = 77
	var pj := [["b2", "b3"], ["r1", "r2"], ["cream", "g2"], ["gr1", "gr2"], ["p1", "p2"], ["y0", "cream"], ["b1", "b2"]]
	for k in 3:
		var seat := 218 + k * 8
		var x := 176 + rp.randi_range(0, 10) + k * 3
		while x < 466 - k * 3:
			if rp.randf() < 0.74:
				PEOPLE.append({"x": x, "seat": seat, "pj": pj[rp.randi_range(0, pj.size() - 1)], "skin": "sk0" if rp.randf() < 0.5 else "br1",
					"r": rp.randf(), "s": rp.randf(), "cap": rp.randf() < 0.18, "hair": "cream" if rp.randf() < 0.15 else "ink"})
			x += rp.randi_range(9, 15)

# ================================================================== 2. A ARENA
## st: {dark: refletores verdes ligados com os fachos (a luta), postes_off: 0..6, neide: 0 apagada/1 piscando/2 acesa,
##      refl: 0 apagado/1 piscada/2 verde, circle: o círculo queimado no chão}
func render_bg(st: Dictionary) -> Dictionary:
	var dark: bool = st.get("dark", false)
	var poff: int = st.get("postes_off", 6 if dark else 0)
	var img: Image = L.blank(640, 360)
	L.R(img, 0, 0, 640, 360, "ink")
	for y in range(46, HOR_B + 1):
		for x in 640:
			P(img, x, y, rampc(["ink", "d1", "b0"], float(y - 46) / 150.0 * 1.8 + 0.1, x, y))
	stars(img, 2002, 48, 170, 300)
	# o morro e as casas
	for x in 640:
		var hy := int(hill(x))
		for y in range(hy, HOR_B + 1):
			P(img, x, y, "ink" if bayer(x, y) < 0.5 else "d1")
		P(img, x, hy, "b0")
	for hs in HOUSES:
		var xi: int = hs.x
		var yi: int = hs.y
		var w: int = hs.w
		var h: int = hs.h
		var wall: String = hs.wall
		L.R(img, xi, yi, w, h, "ink")
		L.R(img, xi + 1, yi + 1, w - 2, h - 1, wall)
		L.R(img, xi, yi, w, 1, "g1" if wall != "br0" else "br1")
		if hs.laje:
			L.R(img, xi + 2, yi - 3, 5, 3, "ink")
			L.R(img, xi + 3, yi - 2, 3, 2, "b1")
	for wd in WINDOWS:
		var p: Vector2i = wd.p
		var on: bool = wd.lit and int(wd.wave) >= poff
		L.R(img, p.x, p.y, 2, 2, "y1" if on else "ink")
		if on:
			shd(img, p.x, p.y + 2, 1)
			shd(img, p.x + 1, p.y + 2, 1)
			if hsh(p.x, p.y, 8) < 0.3:
				P(img, p.x, p.y, "y2")
	# a rua do morro: da caixa-d'água, passando pelos 6 postes, até o portão do campo
	var road := [CAIXA + V(0, 3)]
	for q in POSTES:
		road.append((q as Vector2) + V(0, 1))
	road.append(V(594, 195))
	for i in road.size() - 1:
		var a: Vector2 = road[i]
		var b: Vector2 = road[i + 1]
		L.line(img, int(a.x), int(a.y), int(b.x), int(b.y), "d2")
		L.line(img, int(a.x), int(a.y) + 1, int(b.x), int(b.y) + 1, "ink")
	# a caixa-d'água do morro, no alto
	var cx := int(CAIXA.x)
	var cy := int(CAIXA.y)
	for lx in [cx - 7, cx + 7]:
		L.line(img, lx, cy, lx + (3 if lx < cx else -3), cy - 14, "d2")
	L.R(img, cx - 10, cy - 26, 21, 12, "ink")
	for yy in range(cy - 25, cy - 15):
		for xx in range(cx - 9, cx + 10):
			P(img, xx, yy, rampc(["d1", "st0", "st1"], 1.3 - (xx - cx + 9) * 0.07, xx, yy))
	L.R(img, cx - 9, cy - 25, 19, 1, "st1")
	L.R(img, cx - 6, cy - 22, 3, 1, "d1")   # a escadinha de ferro
	L.R(img, cx - 6, cy - 19, 3, 1, "d1")
	# os 6 postes (lâmpada de braço, virada para a rua)
	for i in POSTES.size():
		var q: Vector2 = POSTES[i]
		var px := int(q.x)
		var py := int(q.y)
		L.R(img, px, py - 12, 1, 12, "g0")
		L.R(img, px - 3, py - 13, 4, 1, "g0")
		var on := i >= poff
		if on:
			glow(img, V(px - 3, py - 10), 1.0, 16.0, 1.0)
			L.R(img, px - 5, py - 12, 4, 1, "y2")
			L.R(img, px - 4, py - 11, 2, 1, "y1")
			P(img, px - 3, py - 10, "y2")
			for k in range(1, 7):
				if bayer(px - 3, py - 11 + k * 2) < 0.6:
					shd(img, px - 3 + (k % 2), py - 11 + k * 2, 1)
		else:
			L.R(img, px - 4, py - 12, 3, 1, "g1")
	# o sobrado da Dona Neide (a janela tem peça própria: brejo_janela_neide)
	neide_house(img, int(st.get("neide", 0 if dark else 2)))
	# o muro do campo, com a pintura gasta
	for y in range(HOR_B, 214):
		for x in 640:
			P(img, x, y, rampc(["ink", "d1", "d2", "g0"], 1.6 + (hsh(x, y, 3) - 0.5) * 0.6 - (0.6 if y > 210 else 0.0), x, y))
	L.R(img, 0, HOR_B, 640, 1, "g0")
	L.text_center(img, "BREJO F.C.", 548, 202, "d2", 1)
	L.text_center(img, "PROIBIDO SOLTAR PIPA", 92, 202, "d2", 1)
	# o portão de ferro do campo, aberto (a rua do morro chega nele)
	L.R(img, 586, 197, 16, 16, "ink")
	for xx in range(587, 601, 3):
		L.R(img, xx, 198, 1, 15, "st1")
	L.R(img, 587, 198, 14, 1, "st2")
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
	if st.get("circle", false):
		blit(img, circle_frame(3), CIRC_RECT.position.x, CIRC_RECT.position.y)
	bleacher(img)
	placar(img)
	var refl: int = st.get("refl", 2 if dark else 0)
	floodlight(img, 14, 1, refl)
	floodlight(img, 626, -1, refl)
	# o alambrado do fundo nos 2 cantos de trás do ringue (no lugar dos gols): na linha de trás da lona, na escala dela
	back_fence(img, 0, 166)
	back_fence(img, 474, 640)
	# o que fica NA FRENTE do público: as estacas e as cordas de trás (máscara do recorte do crowd_back)
	var fm: Image = L.blank(640, 360)
	ring_back(fm)
	blit(img, fm, 0, 0)
	for xx in range(int(x_at(XL_B, CANVAS_TOP)) - 8, int(x_at(XR_B, CANVAS_TOP)) + 9):
		if bayer(xx, CANVAS_TOP + 1) < 0.5:
			shd(img, xx, CANVAS_TOP + 1, -1)
	bench_and_balls(img)
	var side: Image = L.blank(640, 360)
	ring_side(side, dark)
	blit(img, side, 0, 0)
	for xf in [XL_B, XR_B]:
		for x in range(xf - 6, xf + 7):
			if bayer(x, CANVAS_BOT + 1) < 0.7:
				shd(img, x, CANVAS_BOT + 1, -2)
	if dark:
		for rp in [[V(20, 68), V(250, 300)], [V(620, 68), V(390, 300)]]:
			beam_tint(img, rp[0], rp[1], 6.0, 90.0, 0.5, GREEN_MAP)
	return {"bg": img, "fm": fm, "side": side}

func neide_house(img: Image, win: int) -> void:
	var r := NEIDE
	# sobrado de 2 andares, telhado de telha, a janela de cima dá para o campo
	L.R(img, r.position.x, r.position.y + 4, r.size.x, r.size.y - 4, "ink")
	for y in range(r.position.y + 5, r.end.y):
		for x in range(r.position.x + 1, r.end.x - 1):
			P(img, x, y, rampc(["d2", "g0", "g1"], 1.2 - (x - r.position.x) * 0.02 + hsh(x / 2, y / 3, 4) * 0.3, x, y))
	for k in 5:
		L.R(img, r.position.x - 2 + k, r.position.y + 4 - k, r.size.x + 4 - k * 2, 1, "r0" if k % 2 == 0 else "r1")
	L.R(img, r.position.x + 1, r.position.y + 21, r.size.x - 2, 1, "d1")   # a laje do 1º andar
	L.R(img, r.position.x + 22, r.position.y + 25, 7, 11, "ink")           # a porta
	L.R(img, r.position.x + 23, r.position.y + 26, 5, 10, "br1")
	L.R(img, r.position.x + 5, r.position.y + 26, 8, 6, "ink")             # a janela de baixo (sempre fechada)
	L.R(img, r.position.x + 6, r.position.y + 27, 6, 4, "br0")
	L.R(img, r.position.x + 23, r.position.y + 9, 8, 7, "ink")             # a 2ª janela de cima (fechada)
	L.R(img, r.position.x + 24, r.position.y + 10, 6, 5, "br0")
	neide_window(img, win)

func neide_window(img: Image, win: int) -> void:
	var w := NEIDE_WIN
	L.R(img, w.position.x - 1, w.position.y - 1, w.size.x + 2, w.size.y + 2, "ink")
	if win == 0:
		L.R(img, w.position.x, w.position.y, w.size.x, w.size.y, "d1")
		L.R(img, w.position.x, w.position.y, 2, w.size.y, "d2")
		L.R(img, w.position.x + w.size.x - 2, w.position.y, 2, w.size.y, "d2")
	else:
		var lit := "y1" if win == 2 else "y0"
		L.R(img, w.position.x, w.position.y, w.size.x, w.size.y, lit)
		if win == 2:
			L.R(img, w.position.x + 1, w.position.y, w.size.x - 2, 1, "y2")
			# a Dona Neide na janela: o vulto dela com os rolinhos no cabelo
			var nx := w.position.x + 4
			var ny := w.position.y + 2
			L.R(img, nx - 1, ny + 1, 3, 3, "br0")
			L.R(img, nx - 2, ny + 4, 5, 2, "br0")
			P(img, nx - 2, ny, "p1")
			P(img, nx, ny - 1 + 1, "p1")
			P(img, nx + 2, ny, "p1")
			# o brilho dela no beiral e no reboco
			for k in range(-3, w.size.x + 3):
				if bayer(w.position.x + k, w.end.y + 1) < 0.7:
					shd(img, w.position.x + k, w.end.y + 1, 1)
				if bayer(w.position.x + k, w.end.y + 2) < 0.35:
					shd(img, w.position.x + k, w.end.y + 2, 1)
		# as cortinas
		L.R(img, w.position.x, w.position.y, 2, w.size.y, "r1")
		L.R(img, w.position.x + w.size.x - 2, w.position.y, 2, w.size.y, "r1")
	L.R(img, w.position.x - 1, w.end.y, w.size.x + 2, 1, "g1")   # o parapeito

func bleacher(img: Image) -> void:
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
	L.R(img, x0, 213, x1 - x0, 1, "br1")
	for x in range(x0 - 2, x1 + 3):
		if bayer(x, 243) < 0.7:
			shd(img, x, 243, -1)

func placar(img: Image) -> void:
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

func bench_and_balls(img: Image) -> void:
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
	L.R(img, 28, 286, 18, 4, "b2")
	L.R(img, 28, 286, 18, 1, "b3")
	for xx in range(10, 104):
		if bayer(xx, 304) < 0.7:
			shd(img, xx, 304, -1)
	# o SACO DE BOLAS de rede no chão (a boca amarrada em cima), com as bolas brancas aparecendo pela malha,
	# a bola velha de couro solta ao lado (a do troféu) e um cone de treino laranja
	for xx in range(548, 604):
		if bayer(xx, 303) < 0.75:
			shd(img, xx, 303, -2)
	var balls := [V(565, 297), V(576, 297), V(570, 289), V(581, 290)]
	var bag: Image = L.blank(640, 360)
	for bp in balls:
		L.ellipse(bag, bp.x, bp.y, 5.0, 5.0, "white")
		L.ellipse(bag, bp.x + 1.0, bp.y + 1.5, 3.5, 3.0, "cream")
		L.ellipse(bag, bp.x - 1.0, bp.y - 1.0, 1.0, 1.0, "white")
		L.R(bag, int(bp.x), int(bp.y), 2, 2, "d2")
	var bo := ol(bag.get_region(Rect2i(552, 280, 40, 26)))
	# a rede por cima das bolas
	for y in bo.get_height():
		for x in bo.get_width():
			if bo.get_pixel(x, y).a > 0.0 and bo.get_pixel(x, y) != L.C.ink and (posmod(x + y, 4) == 0 or posmod(x - y, 4) == 0):
				bo.set_pixel(x, y, L.C.g1)
	blit(img, bo, 552, 280)
	L.line(img, 571, 284, 573, 278, "ink")
	L.line(img, 576, 284, 574, 278, "ink")
	L.R(img, 572, 276, 3, 3, "ink")
	P(img, 573, 277, "y0")
	# a bola velha de couro, solta
	L.ellipse(img, 596.5, 299.5, 4.5, 4.5, "ink")
	L.ellipse(img, 596.5, 299.5, 3.5, 3.5, "br2")
	L.R(img, 595, 296, 2, 1, "br3")
	L.R(img, 596, 297, 1, 4, "br1")
	# o cone de treino
	for k in 10:
		var hw := 1 + k / 2
		L.R(img, 610 - hw - 1, 292 + k, hw * 2 + 3, 1, "ink")
		L.R(img, 610 - hw, 292 + k, hw * 2 + 1, 1, "white" if k == 4 or k == 5 else ("y0" if k < 3 else "r2"))
		P(img, 610 + hw, 292 + k, "r1" if k >= 3 and k != 4 and k != 5 else ("g3" if k == 4 or k == 5 else "br3"))
	L.R(img, 602, 302, 17, 2, "ink")
	L.R(img, 603, 302, 15, 1, "r1")

func floodlight(img: Image, x: int, dir: int, st: int) -> void:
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
		if st == 0:
			L.R(img, lx + 1, ly + 1, 7, 4, "d2")
			L.R(img, lx + 2, ly + 1, 3, 1, "g0")
		elif st == 1:
			L.R(img, lx + 1, ly + 1, 7, 4, "gr1")
			L.R(img, lx + 2, ly + 1, 4, 2, "gr2")
		else:
			L.R(img, lx + 1, ly + 1, 7, 4, "gr2")
			L.R(img, lx + 2, ly + 1, 4, 2, "gr3")
			P(img, lx + 3, ly + 2, "y2")
	if st == 2:
		glow(img, V(x + 2 * dir, 60), 8.0, 30.0, 0.6)

const BF_BASE := 262   # a linha de trás da lona: o pé do alambrado do fundo
const BF_H := 36       # 48 px do alambrado da frente x a escala da linha de trás (kf 262 = 0,78) ~ 37

func back_fence(img: Image, x0: int, x1: int) -> void:
	## alambrado de tela em losango, o mesmo da frente na escala da linha de trás (malha 5 em vez de 6, canos mais finos)
	var top := BF_BASE - BF_H
	for y in range(top + 3, BF_BASE):
		for x in range(x0, x1):
			if posmod(x + y, 5) == 0 or posmod(x - y, 5) == 0:
				P(img, x, y, "st1" if bayer(x, y) < 0.35 else "g0")
	L.R(img, x0, top + 1, x1 - x0, 2, "ink")
	L.R(img, x0, top + 1, x1 - x0, 1, "st2")
	L.R(img, x0, BF_BASE - 1, x1 - x0, 1, "g0")
	var poles := []
	var n := maxi(1, int(round((x1 - x0) / 40.0)))
	for i in n + 1:
		poles.append(int(round(lerpf(x0 + 2, x1 - 3, float(i) / n))))
	for px in poles:
		L.R(img, px - 1, top, 3, BF_H, "ink")
		L.R(img, px, top, 1, BF_H, "st2")
	# a sombra do pé na grama
	for x in range(x0, x1):
		if bayer(x, BF_BASE) < 0.6:
			shd(img, x, BF_BASE, -1)

func back_post(img: Image, base: Vector2i) -> void:
	## estaca de trás: a mesma de madeira da frente na escala da linha de trás (as cordas de trás são amarradas nela)
	var h := int(round(POST_H * kf(CANVAS_TOP)))
	var ww := 5
	var x0 := base.x - ww / 2
	L.R(img, x0 - 1, base.y - h - 1, ww + 2, h + 2, "ink")
	for y in range(base.y - h, base.y):
		for x in range(x0, x0 + ww):
			var lv := 1.3 + (0.9 if x == x0 else (-0.8 if x == x0 + ww - 1 else 0.0)) + hsh(x, y / 3, 5) * 0.4
			P(img, x, y, rampc(["br0", "br1", "br2", "br3"], lv, x, y))
	L.R(img, x0, base.y - h, ww, 1, "br3")
	for i in 3:
		var ry := base.y - int(round(h * ROPE_F[i]))
		L.R(img, x0, ry - 1, ww, 2, "g2")
		L.R(img, x0, ry - 1, ww, 1, "cream")

func stake(img: Image, base: Vector2i, dark: bool) -> void:
	## estaca de madeira fincada na grama, com a corda enrolada (na luta: a borda verde do refletor)
	var ww := 7
	var x0 := base.x - ww / 2
	L.R(img, x0 - 1, base.y - POST_H - 1, ww + 2, POST_H + 2, "ink")
	for y in range(base.y - POST_H, base.y):
		for x in range(x0, x0 + ww):
			var lv := 1.4 + (0.9 if x == x0 else (-0.8 if x == x0 + ww - 1 else 0.0)) + hsh(x, y / 3, 2) * 0.4
			P(img, x, y, rampc(["br0", "br1", "br2", "br3"], lv, x, y))
	L.R(img, x0, base.y - POST_H, ww, 1, "br3")
	if dark:
		var xr := x0 if base.x < 320 else x0 + ww - 1
		for y in range(base.y - POST_H, base.y - 6):
			P(img, xr, y, "gr2" if bayer(xr, y) < 0.7 else "gr1")
	for i in 3:
		var ry := base.y - int(round(POST_H * ROPE_F[i]))
		L.R(img, x0, ry - 1, ww, 3, "g2")
		L.R(img, x0, ry - 1, ww, 1, "cream")

func ring_back(img: Image) -> void:
	var xl_t := x_at(XL_B, CANVAS_TOP)
	var xr_t := x_at(XR_B, CANVAS_TOP)
	var h_back := int(round(POST_H * kf(CANVAS_TOP)))
	for p in [Vector2i(int(round(xl_t)), CANVAS_TOP), Vector2i(int(round(xr_t)), CANVAS_TOP)]:
		back_post(img, p)
	for i in 3:
		var yb := CANVAS_TOP - int(round(h_back * ROPE_F[i]))
		var x0 := int(round(xl_t)) + 2
		var w := int(round(xr_t - xl_t)) - 3
		for x in range(x0, x0 + w):
			var sag := int(round(2.5 * sin(PI * float(x - x0) / w)))
			P(img, x, yb + sag, "cream")
			P(img, x, yb + sag + 1, "g2")

func ring_side(tgt: Image, dark: bool) -> void:
	var h_back := int(round(POST_H * kf(CANVAS_TOP)))
	for side in [[XL_B, x_at(XL_B, CANVAS_TOP)], [XR_B, x_at(XR_B, CANVAS_TOP)]]:
		var xf: int = side[0]
		var xb := int(round(float(side[1])))
		for i in 3:
			var yf := CANVAS_BOT - int(round(POST_H * ROPE_F[i]))
			var yb := CANVAS_TOP - int(round(h_back * ROPE_F[i]))
			L.line(tgt, xf, yf, xb, yb, "cream")
			L.line(tgt, xf, yf + 1, xb, yb + 1, "g2")
			L.line(tgt, xf, yf + 2, xb, yb + 1, "ink")
		stake(tgt, Vector2i(xf, CANVAS_BOT), dark)

# --- o público de pijama (crowd_back) ---
func crowd(dark: bool, f: int, fm: Image, tint := true) -> Image:
	var img: Image = L.blank(640, 360)
	for pp in PEOPLE:
		var x: int = pp.x
		var seat: int = pp.seat
		var r: float = pp.r
		var s: float = pp.s
		var stand := dark and s < 0.34
		var top := seat - (14 if stand else 10)
		var hx := x
		var arm := ""   # "", "up", "point", "cup", "talk"
		if dark:
			if stand and r < 0.5:
				arm = "point"
			elif f == 1 and r > 0.45:
				arm = "up"
			if f == 1 and not stand:
				top -= 1
		else:
			if r < 0.16:
				arm = "cup"
			if f == 1 and r > 0.62:
				hx += 1 if int(x / 9) % 2 == 0 else -1
				if r > 0.86:
					arm = "talk"
		var pjc: Array = pp.pj
		L.R(img, x - 3, top + 3, 7, seat - top - 3, "ink")
		for yy in range(top + 4, seat):
			for xx in range(x - 2, x + 3):
				P(img, xx, yy, pjc[0] if (yy % 2 == 0) else pjc[1])
		L.ellipse(img, hx + 0.5, top + 1.5, 2.5, 2.5, "ink")
		L.ellipse(img, hx + 0.5, top + 1.5, 1.5, 1.5, pp.skin)
		if pp.cap:
			L.R(img, hx - 1, top - 1, 4, 2, "r1")
		else:
			P(img, hx, top, pp.hair if pp.hair != "ink" else "d2")
		match arm:
			"point":
				L.line(img, x + 3, top + 4, x + 6, top - 4, "ink")
				L.line(img, x + 4, top + 4, x + 7, top - 4, pp.skin)
			"up":
				L.R(img, x - 4, top - 4, 1, 8, "ink")
				L.R(img, x + 4, top - 4, 1, 8, "ink")
				P(img, x - 4, top - 5, pp.skin)
				P(img, x + 4, top - 5, pp.skin)
			"cup":
				L.R(img, x + 2, top + 5, 3, 3, "ink")
				P(img, x + 3, top + 6, "cream")
			"talk":
				L.R(img, x + 3, top + 2, 1, 4, "ink")
				P(img, x + 3, top + 1, pp.skin)
	# recorte: o que está na frente do público (estacas e cordas de trás) fica no _bg
	for y in range(CROWD_Y, CROWD_Y + 100):
		for x in 640:
			if fm.get_pixel(x, y).a > 0.0:
				img.set_pixel(x, y, Color(0, 0, 0, 0))
	if dark and tint:
		for rp in [[V(20, 68), V(250, 300)], [V(620, 68), V(390, 300)]]:
			beam_tint(img, rp[0], rp[1], 6.0, 90.0, 0.5, GREEN_MAP)
	return img.get_region(Rect2i(0, CROWD_Y, 640, 100))

# --- a frente: o alambrado e o garoto do pão espiando pelo buraco (crowd_front) ---
func fence(dark: bool, f: int) -> Image:
	var fl: Image = L.blank(640, 48)
	# o garoto do pão atrás do alambrado, no buraco remendado (ele é quem desenha a página do álbum)
	var kx := 44
	var ky := 18
	if not dark and f == 1:
		ky -= 1
	L.ellipse(fl, kx + 0.5, ky + 0.5, 5.0, 5.0, "ink")
	L.ellipse(fl, kx + 0.5, ky + 0.5, 4.0, 4.0, "sk1")
	L.R(fl, kx - 4, ky - 5, 9, 3, "ink")
	L.R(fl, kx - 3, ky - 4, 7, 2, "r1")
	L.R(fl, kx - 6, ky - 3, 3, 1, "r1")   # a aba do boné virada
	P(fl, kx - 2, ky, "ink")
	P(fl, kx + 1, ky, "ink")
	L.R(fl, kx - 7, ky + 6, 15, 24, "ink")
	for yy in range(ky + 7, ky + 30):
		for xx in range(kx - 6, kx + 7):
			P(fl, xx, yy, "y0" if (yy / 2) % 2 == 0 else "cream")
	if dark:
		# segurando o papel e o lápis: está desenhando o disco
		L.R(fl, kx - 8, ky + 10, 10, 8, "ink")
		L.R(fl, kx - 7, ky + 11, 8, 6, "white")
		L.line(fl, kx - 6, ky + 13, kx - 2, ky + 13, "b1")
		L.line(fl, kx + 3, ky + 9 - f * 2, kx + 6, ky + 14 - f * 2, "y1")
		P(fl, kx + 3, ky + 9 - f * 2, "ink")
	else:
		# o saco de pão debaixo do braço; no quadro 1 ele morde a bengala
		L.R(fl, kx + 3, ky + 10, 8, 10, "ink")
		L.R(fl, kx + 4, ky + 11, 6, 8, "br3")
		L.R(fl, kx + 4, ky + 11, 6, 1, "y0")
		if f == 1:
			L.line(fl, kx + 1, ky + 3, kx + 6, ky + 9, "br2")
	# o alambrado (tela em losango) nos 2 cantos, o buraco com o remendo de arame
	for y in range(6, 48):
		for x in 640:
			if x >= 136 and x <= 504:
				continue
			if posmod(x + y, 6) == 0 or posmod(x - y, 6) == 0:
				var hole := Vector2((x - 44) / 11.0, (y - 26) / 9.0).length() < 1.0
				if hole:
					continue
				P(fl, x, y, "st1" if bayer(x, y) < 0.4 else "g0")
	L.ring(fl, 44.5, 26.5, 12.0, 10.0, 1.0, "br1")
	for y in range(19, 34, 4):
		L.line(fl, 36, y, 52, y + 2, "br1")
	for q in [8, 70, 128, 512, 572, 632]:
		L.R(fl, q - 2, 2, 5, 46, "ink")
		L.R(fl, q - 1, 2, 3, 46, "st1")
		L.R(fl, q - 1, 2, 1, 46, "st2")
	L.R(fl, 0, 3, 136, 3, "ink")
	L.R(fl, 0, 4, 136, 1, "st2")
	L.R(fl, 505, 3, 135, 3, "ink")
	L.R(fl, 505, 4, 135, 1, "st2")
	# a placa torta presa no alambrado da direita
	L.R(fl, 586, 14, 30, 13, "ink")
	L.R(fl, 587, 15, 28, 11, "cream")
	L.R(fl, 587, 15, 28, 1, "white")
	L.text_center(fl, "BREJO", 601, 17, "gr1", 1)
	clear_rect(fl, Rect2i(138, 0, 365, 48))
	return fl

func make_arena() -> void:
	var acesa := render_bg({"dark": false, "postes_off": 0, "neide": 2, "refl": 0})
	var escura := render_bg({"dark": true, "postes_off": 6, "neide": 0, "refl": 2})
	var luta := render_bg({"dark": true, "postes_off": 6, "neide": 0, "refl": 2, "circle": true})
	COMPOS["acesa"] = acesa.bg
	COMPOS["escura"] = escura.bg
	COMPOS["luta"] = luta.bg
	var base_note := "Mesmas camadas e posições das outras arenas (_bg 0,0; _crowd_back 0,180; _crowd_front 0,312; _ropes_side 0,196); faixa do HUD y 0..45 em ink; lona (o gramado do ringue) y 262..342, chão livre x 200..440, pés em y 318."
	save_sheet("arena_brejo_bg", CM + "arena_brejo_bg.png", [luta.bg], 0.0, {"pos": [0, 0],
		"note": "Fase 10c1: ARENA DA LUTA do Visitante (estado ESCURA com o círculo): o campinho de várzea do Brejo F.C. de noite, PARADO. Frente: alambrado remendado (crowd_front), banco de reserva com garrafão e toalha, o saco de bolas de rede com a bola velha de couro solta e um cone. Meio: o CÍRCULO QUEIMADO na grama (o ringue) e as cordas de varal amarradas em 4 estacas de madeira; nos 2 cantos de trás, o alambrado do fundo na escala da linha de trás (sem os gols: o dono pediu). Fundo: arquibancada de madeira de 3 degraus (o povo de pijama está no crowd_back), o placar pintado BREJO 0 x 0 ???, os 2 refletores velhos ACESOS EM VERDE com os fachos. Longe: o morro com as casas APAGADAS, os 6 postes apagados, a caixa-d'água, o sobrado da Dona Neide (janela apagada) e o portão. O DISCO NÃO ESTÁ NO _bg: é a peça ufo_disco por cima (parado no alto, sky_pos). " + base_note})
	save_sheet("arena_brejo_crowd_back", CM + "arena_brejo_crowd_back.png", [crowd(true, 0, luta.fm), crowd(true, 1, luta.fm)], 4.0, {"pos": [0, CROWD_Y],
		"note": "Fase 10c1: o bairro de PIJAMA na arquibancada, na luz verde dos refletores: um terço de pé, metade dos de pé apontando para o disco; quadro 1 = metade ergue os braços e os sentados pulam 1 px. Laço [0,1] a 4 qps (a única coisa que mexe na luta, como em toda arena). Recortado onde as estacas e as cordas de trás ficam na frente."})
	save_sheet("arena_brejo_crowd_front", CM + "arena_brejo_crowd_front.png", [fence(true, 0), fence(true, 1)], 2.0, {"pos": [0, FRONT_Y],
		"note": "Fase 10c1: a frente da luta: o alambrado nos 2 cantos (tela em losango, canos, o buraco remendado com arame) e o GAROTO DO PÃO espiando pelo buraco, desenhando o disco num papel (quadro 1 = o lápis sobe). Laço a 2 qps. Nada no meio (x 138..502)."})
	save_sheet("arena_brejo_ropes_side", CM + "arena_brejo_ropes_side.png", [luta.side.get_region(Rect2i(0, ROPES_Y, 640, SKIRT_BOT - ROPES_Y))], 0.0, {"pos": [0, ROPES_Y],
		"note": "Fase 10c1: as cordas de varal dos lados (da estaca da frente até a estaca de trás) e as 2 estacas de madeira, com a borda verde do refletor. Por cima dos lutadores, como em toda arena. Chão livre x 200..440 vazio."})
	save_sheet("arena_brejo_escura_bg", CM + "arena_brejo_escura_bg.png", [escura.bg], 0.0, {"pos": [0, 0],
		"note": "Fase 10c1: o MESMO _bg da luta SEM o círculo queimado (o disco ainda não pintou o chão): entrada E3..E5 (refletores verdes, disco descendo, cone ligando). As outras 3 camadas são as da luta (arena_brejo_crowd_back/front/ropes_side). Quando o círculo termina de pintar (brejo_circulo quadro 3), trocar por arena_brejo_bg."})
	save_sheet("arena_brejo_acesa_bg", CM + "arena_brejo_acesa_bg.png", [acesa.bg], 0.0, {"pos": [0, 0],
		"note": "Fase 10c1: o campinho ACESO (o bairro com luz): os 6 postes e as janelas do morro acesos, a janela da Dona Neide acesa (com ela e os rolinhos), os refletores APAGADOS, sem círculo e sem disco. Só na entrada (E1, C1) e no fim da vitória (V5/V6: por cima, brejo_circulo quadro 3, porque o círculo fica). Convenção de troca das 4 camadas ao mesmo tempo, sem modulate. " + base_note})
	save_sheet("arena_brejo_acesa_crowd_back", CM + "arena_brejo_acesa_crowd_back.png", [crowd(false, 0, acesa.fm), crowd(false, 1, acesa.fm)], 3.0, {"pos": [0, CROWD_Y],
		"note": "Fase 10c1: o povo de pijama SENTADO CONVERSANDO (alguns com o copinho de café da garrafa térmica); quadro 1 = as cabeças viram para o vizinho e 2 gesticulam. Laço a 3 qps. Na E2 (4º poste apagado) a torcida para: congelar no quadro 0 e trocar pelo arena_brejo_crowd_back quando os refletores acendem. Na vitória use arena_brejo_vitoria_crowd_back (comemorando sem o verde)."})
	save_sheet("arena_brejo_acesa_crowd_front", CM + "arena_brejo_acesa_crowd_front.png", [fence(false, 0), fence(false, 1)], 2.0, {"pos": [0, FRONT_Y],
		"note": "Fase 10c1: a frente ACESA: o mesmo alambrado e o garoto do pão com o saco de pão debaixo do braço (quadro 1 = morde a bengala). Laço a 2 qps. Nada no meio (x 138..502)."})
	save_sheet("arena_brejo_vitoria_crowd_back", CM + "arena_brejo_vitoria_crowd_back.png", [crowd(true, 0, acesa.fm, false), crowd(true, 1, acesa.fm, false)], 4.0, {"pos": [0, CROWD_Y],
		"note": "Fase 10c1: o povo de pijama COMEMORANDO na luz de volta (as poses do arena_brejo_crowd_back, sem o verde dos refletores): V4..V6 da vitória, com o arena_brejo_acesa_bg. Laço [0,1] a 4 qps."})
	var side_a: Image = acesa.side
	save_sheet("arena_brejo_acesa_ropes_side", CM + "arena_brejo_acesa_ropes_side.png", [side_a.get_region(Rect2i(0, ROPES_Y, 640, SKIRT_BOT - ROPES_Y))], 0.0, {"pos": [0, ROPES_Y],
		"note": "Fase 10c1: as cordas e as estacas sem a borda verde (refletores apagados)."})
	for id in ["arena_brejo_bg", "arena_brejo_escura_bg", "arena_brejo_acesa_bg"]:
		check_hud(F[id][0], id)
	for id in ["arena_brejo_crowd_front", "arena_brejo_acesa_crowd_front"]:
		check_clear(F[id][0], 138, 502, id)
		check_clear(F[id][1], 138, 502, id + " q1")
	for id in ["arena_brejo_ropes_side", "arena_brejo_acesa_ropes_side"]:
		check_clear(F[id][0], 200, 440, id)

# ================================================================== 3. LUZES: postes, janela da Neide, refletores, círculo
func make_luzes() -> void:
	var frames := []
	for k in 7:
		var b: Image = render_bg({"dark": false, "postes_off": k, "neide": 0, "refl": 0}).bg
		frames.append(b.get_region(POSTES_RECT))
	save_sheet("brejo_postes", CM + "brejo_postes.png", frames, 0.0, {"pos": [POSTES_RECT.position.x, POSTES_RECT.position.y],
		"anim": {"apagando": [0, 1, 2, 3, 4, 5, 6], "acendendo": [6, 5, 4, 3, 2, 1, 0]},
		"note": "Fase 10c1: A ONDA DOS POSTES (recorte opaco 640x152 do céu e do morro, por cima do arena_brejo_acesa_bg). Quadro k = os k postes de cima apagados (0 = os 6 acesos ... 6 = todos apagados), da CAIXA-D'ÁGUA ATÉ O CAMPO; as janelas do morro apagam junto com o poste delas (a onda sai da caixa). E2: 0→6, 0,15 s cada (1ª vez); C1: 0→3→6 (0,2 s). V5: 6→0 (o campo acende primeiro). A JANELA DA DONA NEIDE NÃO MUDA AQUI (está apagada em todos os quadros): ela é a peça brejo_janela_neide, desenhada por cima. Só com os refletores apagados (é recorte do estado aceso): quando eles acendem (E3) trocar para o arena_brejo_escura_bg, que já tem tudo apagado."})
	var base_off: Image = render_bg({"dark": false, "postes_off": 6, "neide": 0, "refl": 0}).bg
	var wr := Rect2i(NEIDE_WIN.position - Vector2i(4, 2), NEIDE_WIN.size + Vector2i(8, 6))
	var nf := []
	for n in 3:
		var b: Image = render_bg({"dark": false, "postes_off": 6, "neide": n, "refl": 0}).bg
		nf.append(b.get_region(wr))
	save_sheet("brejo_janela_neide", CM + "brejo_janela_neide.png", nf, 0.0, {"pos": [wr.position.x, wr.position.y],
		"anim": {"apagada": [0], "piscando": [1], "acesa": [2], "volta": [1, 0, 2]},
		"note": "Fase 10c1: a JANELA DA DONA NEIDE (recorte opaco, por cima do brejo_postes): 0 apagada, 1 meia-luz, 2 acesa com ela na janela (rolinhos no cabelo) e o brilho no parapeito. Entrada: quadro 2 até o brejo_postes chegar no 6, aí 0 (ela apaga com o último poste). Vitória V6: é a ÚLTIMA luz: 1 (0,08 s) → 0 (0,08 s) → 2 e fica. Igual ao arena_brejo_acesa_bg com o quadro 2."})
	var rf := []
	for n in 3:
		var b: Image = render_bg({"dark": false, "postes_off": 6, "neide": 0, "refl": n}).bg
		rf.append(diff_overlay(b, base_off, REFL_RECT))
	rf[0] = L.blank(REFL_RECT.size.x, REFL_RECT.size.y)
	save_sheet("brejo_refletores", CM + "brejo_refletores.png", rf, 0.0, {"pos": [REFL_RECT.position.x, REFL_RECT.position.y],
		"anim": {"apagado": [0], "piscada": [1], "verde": [2], "acende": [1, 0, 2]},
		"note": "Fase 10c1: as cabeças dos 2 REFLETORES VELHOS (sobreposição 640x48 transparente fora das 2 cabeças, só cores da paleta): 0 apagado (vazio), 1 piscada (verde fraco, sem halo), 2 verde (aceso com o halo). E3: 1 (0,06 s) → 0 (0,06 s) → 2 e logo troca a arena para arena_brejo_escura_bg (que já tem as cabeças acesas e os fachos). V4: os refletores apagam = trocar para o arena_brejo_acesa_bg com o brejo_postes 6 (some esta peça). Fica por cima do brejo_postes."})
	var cf := []
	for k in 4:
		cf.append(circle_frame(k))
	save_sheet("brejo_circulo", CM + "brejo_circulo.png", cf, 0.0, {"pos": [CIRC_RECT.position.x, CIRC_RECT.position.y],
		"anim": {"pinta": [0, 1, 2], "aceso": [2], "queimado": [3]},
		"note": "Fase 10c1: o CÍRCULO na grama (sobreposição 440x100, transparente fora do anel; logo acima do _bg, abaixo do público e dos lutadores). 0..2 = a luz do disco pinta de dentro para fora (0,1 s cada, E5), anel branco-azul aceso; 2 fica enquanto o cone estiver ligado; 3 = o anel QUEIMADO (brasa, terra e grama escura), o mesmo que já está desenhado no arena_brejo_bg. Na vitória o círculo FICA: por cima do arena_brejo_acesa_bg use o quadro 3."})

func circle_frame(k: int) -> Image:
	var im: Image = L.blank(CIRC_RECT.size.x, CIRC_RECT.size.y)
	var fr: float = [0.36, 0.68, 1.0, 1.0][k]
	for y in CIRC_RECT.size.y:
		for x in CIRC_RECT.size.x:
			var sx := x + CIRC_RECT.position.x
			var sy := y + CIRC_RECT.position.y
			var e := Vector2((sx - CIRC_C.x) / (CIRC_RX * fr), (sy - CIRC_C.y) / (CIRC_RY * fr)).length()
			if k < 3:
				if absf(e - 1.0) < 0.05 / fr:
					P(im, x, y, "white" if absf(e - 1.0) < 0.02 / fr else ("b3" if bayer(sx, sy) < 0.7 else "y2"))
				elif e < 1.0 and bayer(sx, sy) < 0.16 + 0.22 * e:
					P(im, x, y, "b3" if e > 0.8 else "b2")
				elif e < 1.0 + 0.12 / fr and e >= 1.0 and bayer(sx, sy) < 0.4:
					P(im, x, y, "b2")
			else:
				if absf(e - 1.0) < 0.05:
					var c := "ink" if bayer(sx, sy) < 0.55 else ("br0" if hsh(sx, sy, 1) > 0.15 else "y0")
					if hsh(sx, sy, 11) < 0.03:
						c = "r2"
					P(im, x, y, c)
				elif absf(e - 1.0) < 0.09 and bayer(sx, sy) < 0.5:
					P(im, x, y, "gr0" if hsh(sx, sy, 3) < 0.7 else "br0")
	return im

# ================================================================== 4. O DISCO, O CONE E A ESCADINHA
const DISC_FW := 176
const DISC_FH := 60
const DISC_PIV := Vector2i(88, 34)

func disc_img(f: int) -> Image:
	var im: Image = L.blank(DISC_FW, DISC_FH)
	var c := Vector2(DISC_PIV)
	var rx := 62.0
	var ry := 11.0
	# halo: pontinhos de céu clareado (sem alfa parcial), nunca acima da faixa do HUD quando parado no alto
	for y in range(4, DISC_FH):
		for x in DISC_FW:
			var d := Vector2((x - c.x) / (rx * 1.35), (y - c.y - 2) / (ry * 2.4)).length()
			if d > 0.9 and d < 1.25 and bayer(x, y) < 0.32 * (1.25 - d) / 0.35:
				P(im, x, y, "b0" if bayer(x, y) < 0.2 else "b1")
	L.ellipse(im, c.x, c.y - ry * 0.7, rx * 0.36 + 1.0, ry * 1.2 + 1.0, "ink")
	for y in range(int(c.y - ry * 2.0), int(c.y)):
		for x in range(int(c.x - rx * 0.36), int(c.x + rx * 0.36) + 1):
			if Vector2((x - c.x) / (rx * 0.36), (y - (c.y - ry * 0.7)) / (ry * 1.2)).length() <= 1.0:
				var lv := 1.8 - (x - c.x) / (rx * 0.36) - float(y - c.y + ry * 2.0) / (ry * 2.0) * 0.6
				P(im, x, y, rampc(["b0", "b1", "b2", "b3"], lv, x, y))
	# o reflexo na cúpula e a sombra de alguém lá dentro
	L.R(im, int(c.x) - 10, int(c.y) - 18, 3, 1, "white")
	L.R(im, int(c.x) - 12, int(c.y) - 17, 2, 1, "b3")
	L.ellipse(im, c.x + 4, c.y - 11, 3.0, 3.0, "b0")
	P(im, int(c.x) + 3, int(c.y) - 15, "gr3")
	L.ellipse(im, c.x, c.y, rx + 1.0, ry + 1.0, "ink")
	for y in range(int(c.y - ry), int(c.y + ry) + 1):
		for x in range(int(c.x - rx), int(c.x + rx) + 1):
			var e := Vector2((x - c.x) / rx, (y - c.y) / ry)
			if e.length() <= 1.0:
				var lv := 3.0 - (y - c.y + ry) / (2.0 * ry) * 3.2 - e.x * 0.5
				P(im, x, y, rampc(["st0", "st1", "st2", "st3", "white"], lv, x, y))
	# rebites e a costura das chapas
	for i in range(-5, 6):
		var sx := int(c.x + i * 11)
		var sy := int(c.y - ry * sqrt(maxf(0.0, 1.0 - pow(i * 11 / rx, 2.0))) * 0.55)
		P(im, sx, sy, "st1")
	var n := int(rx / 5.0)
	for i in range(-n, n + 1):
		var lx := int(c.x + i * 5)
		var ly := int(c.y + 1)
		var ph := posmod(i + f, 3)
		var col := "y2" if ph == 0 else ("gr3" if ph == 1 else "b3")
		L.R(im, lx, ly, 2, 2, col)
		if ph == 0:
			P(im, lx, ly - 1, "white")
	L.R(im, int(c.x - rx) + 2, int(c.y) - 1, int(rx * 2) - 3, 1, "ink")
	# a boca de luz embaixo
	L.ellipse(im, c.x, c.y + ry * 0.85, rx * 0.32, 2.5, "ink")
	L.ellipse(im, c.x, c.y + ry * 0.85, rx * 0.28, 1.6, "b3")
	L.R(im, int(c.x - rx * 0.15), int(c.y + ry * 0.85), int(rx * 0.3), 1, "white")
	# a antena de cima (a mesma do chapéu dele)
	L.R(im, int(c.x), int(c.y - ry * 2.0) - 6, 1, 5, "g2")
	L.ellipse(im, c.x + 0.5, c.y - ry * 2.0 - 7, 1.5, 1.5, "gr3" if f == 0 else "y2")
	return im

func cone_img(from_y: int) -> Image:
	## o cone de luz do disco até o círculo: o _bg escuro (sem o círculo) clareado para o azul em pontilhado; só as
	## cores trocadas ficam opacas (o resto transparente). Fica logo acima do _bg, abaixo do público e dos lutadores.
	var src: Image = COMPOS["escura"]
	var im: Image = L.blank(CONE_RECT.size.x, CONE_RECT.size.y)
	var top := Vector2(320, from_y)
	for y in range(CONE_RECT.position.y, CONE_RECT.end.y):
		for x in range(CONE_RECT.position.x, CONE_RECT.end.x):
			if y < from_y:
				continue
			var t := clampf((y - from_y) / (CIRC_C.y - from_y), 0.0, 1.0)
			var hw := lerpf(18.0, CIRC_RX, t)
			var d := absf(x - 320.0) / hw
			var on := false
			var k := 0.0
			if y <= CIRC_C.y and d < 1.0:
				k = 0.5 * (1.0 - d * d * 0.6) * (1.0 - t * 0.25)
				if d > 0.92:
					k = 0.85
				on = true
			var e := Vector2((x - CIRC_C.x) / CIRC_RX, (y - CIRC_C.y) / CIRC_RY).length()
			if e < 1.0:
				k = maxf(k, 0.62 * (1.0 - e * 0.5))
				on = true
			if on and bayer(x, y) < k:
				var c: Color = src.get_pixel(x, y)
				for key in BLUE_MAP:
					if c == L.C[key]:
						P(im, x - CONE_RECT.position.x, y - CONE_RECT.position.y, BLUE_MAP[key])
						break
	return im

func ladder(len_px: int) -> Image:
	var w := 14
	var im: Image = L.blank(w, 172)
	if len_px <= 0:
		return im
	for side in [1, w - 3]:
		L.R(im, side - 1, 0, 3, len_px, "ink")
		L.R(im, side, 0, 1, len_px, "st2")
	for y in range(6, len_px - 1, 8):
		L.R(im, 1, y, w - 2, 2, "ink")
		L.R(im, 2, y, w - 4, 1, "st3")
	L.R(im, 0, len_px - 2, 4, 2, "ink")
	L.R(im, w - 4, len_px - 2, 4, 2, "ink")
	return im

func make_disco() -> void:
	save_sheet("ufo_disco", CM + "ufo_disco.png", [disc_img(0), disc_img(1)], 2.0, {"pivot": [DISC_PIV.x, DISC_PIV.y],
		"sky_pos": [DISC_SKY.x, DISC_SKY.y], "low_pos": [DISC_LOW.x, DISC_LOW.y], "hatch": [0, 11], "anim": {"luzes": [0, 1]},
		"note": "Fase 10c1: O DISCO (176x60, pivô (88,34) = centro do casco): casco de aço rebitado com a faixa de luzinhas (amarelo/verde/azul correndo), cúpula de vidro com o reflexo e a sombra de alguém lá dentro, a antena, a boca de luz embaixo e o halo em pontinhos (só paleta). Na LUTA fica PARADO em sky_pos (320,76): o topo da cúpula em y 53 e o halo nunca entra na faixa do HUD (y<46). Luzinhas em laço [0,1] a 2 qps (pode cortar: o quadro 0 parado também serve). E4: desce de y -30 até low_pos (320,122) freando; E7 sobe de volta para sky_pos; V4 sai por cima. Fica por cima do _bg, do brejo_postes, do brejo_circulo, do ufo_cone e da ufo_escada, e ABAIXO do crowd_back. A boca de luz (onde nasce o cone e onde pendura a escadinha) fica em pivô + hatch (0,11)."})
	var cone_low := cone_img(DISC_LOW.y + 12)
	var cone_sky := cone_img(DISC_SKY.y + 12)
	save_sheet("ufo_cone", CM + "ufo_cone.png", [cone_low, cone_sky], 0.0, {"pos": [CONE_RECT.position.x, CONE_RECT.position.y],
		"anim": {"baixo": [0], "alto": [1]},
		"note": "Fase 10c1: o CONE DE LUZ do disco até o círculo (448x268 em (96,84)), em pontilhado: é o _bg da arena clareado para o azul (só os pixels trocados, o resto transparente; sem alfa parcial). Quadro 0 = do disco BAIXO (low_pos: E5, E6, V2); quadro 1 = do disco NO ALTO (sky_pos: C2 da entrada curta e V1c). 1 quadro, liga e desliga seco (sem fade). Logo acima do _bg e do brejo_circulo, abaixo da ufo_escada, do disco, do público e dos lutadores (ele desce DENTRO da luz). Calculado sobre o arena_brejo_escura_bg."})
	var lf := [ladder(10), ladder(84), ladder(166)]
	save_sheet("ufo_escada", CM + "ufo_escada.png", lf, 0.0, {"pivot": [7, 0], "anim": {"recolhida": [0], "meio": [1], "no_chao": [2]},
		"note": "Fase 10c1: a ESCADINHA do disco (14x172, pivô (7,0) = o topo, pendurado na boca de luz: posição do disco + hatch). 0 recolhida (só o toco), 1 no meio, 2 no chão: com o disco em low_pos o pé da escada bate em y 300 (o centro do círculo, onde ele toca o chão aos 2,75 s). E6: 0→1→2 (2 quadros, 'clank'); E7/V4: 2→1→0. Na V2 o disco desce ao lado dele: a escada serve em qualquer x (é reta)."})

# ================================================================== 5. A MÁSCARA SOLTA (objeto do K.O.)
func mask_px(u: float, v: float) -> String:
	## a máscara de borracha de gente vista de frente, em coordenadas locais (centro 0,0; ~14x17)
	var e := Vector2(u / 7.0, v / 8.5).length()
	if e > 1.0:
		return ""
	if v < -5.0 and e > 0.55:
		return "br1" if v < -6.5 else "br0"          # o cabelo pintado
	if Vector2(u + 3.0, v + 1.5).length() < 1.3 or Vector2(u - 2.5, v + 1.5).length() < 1.3:
		return "ink"                                  # os buracos dos olhos
	if v > -4.4 and v < -3.4 and absf(absf(u) - 2.8) < 1.6:
		return "br0"                                  # a sobrancelha pintada
	if absf(v - 1.6) < 0.6 and absf(u) < 2.5:
		return "br1"                                  # o bigode de cabeça para baixo
	if absf(v - (3.6 + 0.06 * u * u)) < 0.55 and absf(u) < 3.6:
		return "r2"                                   # o sorriso pintado
	if Vector2(u + 4.2, v - 1.8).length() < 1.0 or Vector2(u - 4.0, v - 1.8).length() < 1.0:
		return "r3"                                   # as bochechas
	return "sk2" if (u + v * 0.6) < 2.5 else "sk1"

func mascara(frame: int) -> Image:
	var im: Image = L.blank(20, 20)
	var c := V(9.5, 9.5)
	if frame < 3:
		var a: float = [0.0, 2.2, 4.3][frame]
		for y in 20:
			for x in 20:
				var p := (V(x + 0.5, y + 0.5) - c).rotated(-a)
				var col := mask_px(p.x, p.y)
				if col != "":
					P(im, x, y, col)
	else:
		# caída virada no chão: achatada, a boca virada para cima, amassada
		for y in 20:
			for x in 20:
				var u := (x + 0.5 - c.x) * 0.95
				var v := (y + 0.5 - 14.0) * 2.0
				var col := mask_px(u, v)
				if col != "":
					P(im, x, y, col)
		P(im, 13, 13, "sk1")
		P(im, 14, 12, "sk1")
	var o := ol(im)
	if frame == 3:
		for x in range(3, 17):
			if bayer(x, 19) < 0.6 and o.get_pixel(x, 19).a == 0.0:
				P(o, x, 19, "ink")
	return o

func make_mascara() -> void:
	save_sheet("mascara_solta", CM + "mascara_solta.png", [mascara(0), mascara(1), mascara(2), mascara(3)], 12.0,
		{"pivot": [10, 10], "anim": {"gira": [0, 1, 2], "caida": [3]},
		"note": "Fase 10c1: a MÁSCARA SOLTA do Visitante (20x20, pivô no centro): a cara de borracha de gente (pele rosada, cabelo e sobrancelha pintados, olhos vazados, bigode de cabeça para baixo, sorriso pintado e bochechas). 0..2 = girando no ar (K2: arco de ~24 px em 0,95 s, laço a 12 qps); 3 = caída virada no chão, achatada, com a sombra (fica ao lado do corpo até o fim). Objeto próprio porque o arco passa do quadro 128x136. Se o Artista de Personagens entregar a máscara junto da folha dele, vale a dele (mesmo id, mesmo tamanho)."})

# ================================================================== 6. ÍCONES: passiva BORRACHA e o estilo world_disco
func icon_borracha(sz: int) -> Image:
	var im: Image = L.blank(sz, sz)
	if sz >= 16:
		# a luva de borracha de 3 dedos, de frente, e os 3 anéis do quique saindo dela
		pmap(im, 6, 2, [
			".##.##.##.",
			"#ss#ss#ss#",
			"#SS#SS#SS#",
			"#SSSSSSSs#",
			"#SSSSSSSs#",
			"#SSSSSSss#",
			"#SSSSSsss#",
			".#SSSssss#",
			"..#sssss#.",
			"..#ccccc#.",
			"..#ccccc#.",
			"...#####..",
		], {"#": "ink", "s": "sk1", "S": "sk2", "c": "cream"})
		P(im, 8, 6, "white")
		P(im, 9, 5, "white")
		for k in 3:
			var r := 2.0 + k * 1.6
			for a in range(-6, 7):
				var ang := PI + a * 0.16
				var x := int(round(6.0 + cos(ang) * r))
				var y := int(round(8.0 + sin(ang) * r * 1.2))
				if x >= 0 and y >= 0 and x < 16 and y < 16 and im.get_pixel(x, y).a == 0.0:
					P(im, x, y, "white" if k == 0 else ("g3" if k == 1 else "g2"))
	else:
		pmap(im, 3, 0, [
			"#.#.#.",
			"#S#S#.",
			"#SSSs#",
			"#SSSs#",
			"#SSss#",
			".#sss#",
			".#ccc#",
			".#####",
		], {"#": "ink", "s": "sk1", "S": "sk2", "c": "cream"})
		for q in [[1, 2, "white"], [0, 4, "g3"], [1, 6, "white"]]:
			P(im, q[0], q[1], q[2])
	return im

func make_icons() -> void:
	save_sheet("adv_borracha", "ui/adv_borracha.png", [icon_borracha(16)], 0.0,
		{"note": "Fase 10c1: passiva adv_borracha (BORRACHA) do Visitante 16x16: a LUVA DE BORRACHA DE 3 DEDOS dele (rosada, punho creme) com os 3 anéis do quique saindo para a esquerda. É também o ícone que sobe com o aviso BOING!/ESCORREGOU! [ROT world_boing / world_escorregou] na luta, como os outros adv_* (SUMIU!, ATRAVESSOU, JÁ VI!)."})
	save_sheet("adv_borracha_9", "ui/adv_borracha_9.png", [icon_borracha(9)], 0.0, {"note": "Fase 10c1: adv_borracha 9x9 (o cartão do adversário no HUD dele): a luva de 3 dedos com 2 risquinhos de quique."})
	var im: Image = L.blank(16, 16)
	pmap(im, 1, 3, [
		"YYYYYYYYYYYYYY",
		"yyyyyyyyyyyyyy",
		"GGGGGGGGGGGGgg",
		"GGGGGGGGGGGGgg",
		"GGGGGGYGGGGGgg",
		"GGGGGG.yGGGGgg",
		"GGGGG...GGGGgg",
		"GGGG.....GGGgg",
		"GGG.......GGg.",
	], {"Y": "y1", "y": "y0", "G": "gr3", "g": "gr2"})
	# a faixa amarela da lateral (o olho dele) e o friso
	for yy in range(5, 12):
		P(im, 2, yy, "y1")
	var o := ol(im)
	cat_stamp(o, 10, 0, "gr1")
	save_sheet("icon_style_world_disco", "ui/icon_style_world_disco.png", [o], 0.0,
		{"note": "Fase 10c1: estilo CALÇÃO DISCO (world_disco, shorts_color): calção VERDE-LIMO (a pele dele) com o cós e a faixa da lateral AMARELOS (o olho dele), com o carimbo do gato (como os outros estilos da noite). A opção em disciples.json só troca a cor do calção (gr2/gr3 com o claro amarelo): a faixa estampada NO LUTADOR seria camada nova do Artista de Personagens (não existe)."})

# ================================================================== 7. TROFÉU: a bola chamuscada do Brejo (lugar 3)
func ball_px(u: float, v: float) -> String:
	## a bola de couro velha (a do saco de bolas do Brejo): gomos marrons com a costura e o cadarço de couro em cima
	var d := Vector2(u, v).length()
	if d > 8.0:
		return ""
	if absf(u) < 2.2 and v > -7.0 and v < -3.0:
		if absf(u) < 0.6:
			return "br1"
		return "cream" if posmod(int(floor(v)), 2) == 0 else "g3"
	var seam := absf(u - 0.35 * v * 0.0) < 0.5 and v >= -3.0 or absf(v - 1.5 - u * 0.15) < 0.5 or absf(absf(u) - 4.6 - v * 0.1) < 0.45
	if seam:
		return "br1"
	var lv := 2.6 - (u * 0.18 + v * 0.22) - d * 0.12
	if lv > 2.7:
		return "y0"
	return "br3" if lv > 1.7 else ("br2" if lv > 0.9 else "br1")

func trophy(rare: bool) -> Image:
	var im: Image = L.blank(44, 30)
	L.R(im, 3, 23, 38, 7, "ink")
	L.R(im, 4, 24, 36, 1, "br3")
	L.R(im, 4, 25, 36, 2, "br2")
	L.R(im, 4, 27, 36, 2, "br1")
	L.R(im, 17, 26, 10, 2, "y1" if rare else "y0")
	P(im, 17, 26, "y2" if rare else "y1")
	# o tufo de grama queimada em anel em volta da bola (o círculo do disco)
	for x in range(5, 40):
		var e := absf(x - 22.0) / 17.0
		if e <= 1.0:
			var yy := 22
			var c := "gr1" if hsh(x, 1, 2) < 0.5 else "gr0"
			if e > 0.62:
				c = ("gr3" if bayer(x, yy) < 0.5 else "gr2") if rare else ("ink" if bayer(x, yy) < 0.5 else "br0")
			P(im, x, yy, c)
			if hsh(x, 3, 4) < 0.5:
				P(im, x, yy - 1, c if e > 0.62 else "gr1")
	var top: Image = L.blank(44, 30)
	var cb := V(22.0, 13.5)
	for y in 30:
		for x in 44:
			var c := ball_px(x + 0.5 - cb.x, y + 0.5 - cb.y)
			if c != "":
				# chamuscada: a metade de baixo enegrecida em pontilhado
				var low := (y - cb.y) / 8.0
				if low > 0.15 and bayer(x, y) < low * 0.9:
					c = "d2" if c == "br3" or c == "y0" else ("br0" if c == "br2" else "ink")
				P(top, x, y, c)
	var o := ol(top)
	blit(im, o, 0, 0)
	if rare:
		for y in range(12, 30):
			for x in 44:
				var e := Vector2((x - 22.0) / 21.0, (y - 22.0) / 5.0).length()
				if e > 0.85 and e < 1.25 and im.get_pixel(x, y).a == 0.0 and bayer(x, y) < 0.35:
					P(im, x, y, "gr2")
		for q in [[5, 6], [39, 4], [37, 14]]:
			pmap(im, q[0] - 1, q[1] - 1, [".#.", "#W#", ".#."], {"#": "gr3", "W": "y2"})
	else:
		for q in [[30, 9], [31, 7]]:
			P(im, q[0], q[1], "g1")   # a fumacinha
	return im

func make_trophies() -> void:
	save_sheet("trophy_final_bola", "chave_mundial/trophy_final_bola.png", [trophy(false)], 0.0,
		{"pivot": [22, 29], "note": "Fase 10c1: troféu bola_brejo (LUGAR 3 da prateleira): a BOLA DE COURO VELHA do saco de bolas do Brejo, CHAMUSCADA embaixo, num tufo de grama com o ANEL QUEIMADO da luz do disco em volta, com a fumacinha, no pedestal de madeira com plaquinha. 44x30, pivô (22,29) = meio da base, como os outros troféus (no nicho 64x38 fica em (10,7))."})
	save_sheet("trophy_final_bola_rare", "chave_mundial/trophy_final_bola_rare.png", [trophy(true)], 0.0,
		{"pivot": [22, 29], "note": "Fase 10c1: troféu RARO (desafio VENÇA COM METADE DA VIDA): a mesma bola com o ANEL ACESO EM VERDE (halo pontilhado e brilhinhos verdes) e a plaquinha dourada. 44x30, pivô (22,29)."})

# ================================================================== 8. ÁLBUM: comic_w4 (e rara) e comic_final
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
			var xi := s - 1 - j
			var yj := s - 1 - i
			var x2 := (PW - 1 - xi) if right else xi
			var y2 := yj if top else (PH - 1 - yj)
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

func pen(im: Image, a: Vector2, b: Vector2, c := "b1", wob := 0.7, thick := 1) -> void:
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
		if thick > 1:
			P(im, q.x + 1, q.y, c)
			P(im, q.x, q.y + 1, c)
		prev = q

func pen_poly(im: Image, pts: Array, c := "b1", closed := false, wob := 0.7, thick := 1) -> void:
	for i in pts.size() - 1:
		pen(im, pts[i], pts[i + 1], c, wob, thick)
	if closed:
		pen(im, pts[pts.size() - 1], pts[0], c, wob, thick)

func pen_oval(im: Image, cx: float, cy: float, rx: float, ry: float, c := "b1", wob := 0.4, a0 := 0.0, a1 := TAU, thick := 1) -> void:
	var pts := []
	var n := int(maxf(rx, ry) * 1.2) + 8
	for i in n + 1:
		var a := lerpf(a0, a1, float(i) / n)
		pts.append(Vector2(cx + cos(a) * rx, cy + sin(a) * ry))
	pen_poly(im, pts, c, false, wob, thick)

func hatch(im: Image, r: Rect2i, inside: Callable, c := "b2", step := 3, dir := 1) -> void:
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			if posmod(x * dir + y, step) == 0 and inside.call(x, y):
				P(im, x, y, c)

func marker(im: Image, r: Rect2i, inside: Callable, c: String, off := Vector2i(1, 1)) -> void:
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			if inside.call(x - off.x, y - off.y) and (y % 4 != 0 or bayer(x, y) < 0.5):
				P(im, x, y, c)

func fillsoft(im: Image, r: Rect2i, inside: Callable, c: String, k := 0.5) -> void:
	## lápis de cor: preenche em pontilhado (a textura do papel aparece)
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			if inside.call(x, y) and bayer(x, y) < k:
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

func panel_box(im: Image, r: Rect2i, c := "b1", wob := 0.6) -> void:
	pen_poly(im, [Vector2(r.position), Vector2(r.end.x, r.position.y), Vector2(r.end), Vector2(r.position.x, r.end.y)], c, true, wob)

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

func signature(im: Image, x: int, y: int, c := "b1") -> void:
	pen_poly(im, [Vector2(x, y + 3), Vector2(x + 4, y), Vector2(x + 6, y + 4), Vector2(x + 10, y + 1), Vector2(x + 13, y + 4),
		Vector2(x + 18, y), Vector2(x + 20, y + 3), Vector2(x + 30, y + 2)], c, false, 0.3)

func vulto_doodle(im: Image, cx: float, top: float, h: float, w: float, c: String, wob: float, ears := true, filled := false, thick := 1) -> void:
	## o vulto de capuz, desenhado por gente comum: cabeça, orelhas de gato, faixa dos olhos, corpo, braços, pernas
	var hr := w * 0.42
	var hy := top + hr
	if filled:
		for y in range(int(top - 3), int(top + h) + 1):
			for x in range(int(cx - w), int(cx + w) + 1):
				var inh := Vector2((x - cx) / hr, (y - hy) / hr).length() <= 1.0
				var inb := y > hy + hr * 0.6 and y < top + h * 0.72 and absf(x - cx) < w * (0.5 + (y - hy) / h * 0.4)
				var inl := y >= top + h * 0.72 and y <= top + h and (absf(x - (cx - w * 0.3)) < w * 0.16 or absf(x - (cx + w * 0.3)) < w * 0.16)
				var inear := y < hy and y >= top - 3 and (absf(x - (cx - hr * 0.7)) < 1.6 - (hy - y) * 0.25 or absf(x - (cx + hr * 0.7)) < 1.6 - (hy - y) * 0.25)
				if inh or inb or inl or (ears and inear):
					P(im, x, y, c)
		P(im, int(cx - hr * 0.4), int(hy), "white")
		P(im, int(cx + hr * 0.4), int(hy), "white")
		return
	pen_oval(im, cx, hy, hr, hr, c, wob * 0.4, 0.0, TAU, thick)
	if ears:
		pen(im, V(cx - hr * 0.8, hy - hr * 0.5), V(cx - hr * 0.7, top - 3), c, wob * 0.2, thick)
		pen(im, V(cx - hr * 0.7, top - 3), V(cx - hr * 0.2, hy - hr * 0.8), c, wob * 0.2, thick)
		pen(im, V(cx + hr * 0.8, hy - hr * 0.5), V(cx + hr * 0.7, top - 3), c, wob * 0.2, thick)
		pen(im, V(cx + hr * 0.7, top - 3), V(cx + hr * 0.2, hy - hr * 0.8), c, wob * 0.2, thick)
	pen(im, V(cx - hr, hy), V(cx + hr, hy), c, wob * 0.2, thick)
	var sh := hy + hr
	var hip := top + h * 0.68
	pen_poly(im, [V(cx - w * 0.45, sh + 1), V(cx - w * 0.5, hip), V(cx + w * 0.5, hip), V(cx + w * 0.45, sh + 1)], c, false, wob, thick)
	pen(im, V(cx - w * 0.45, sh + 2), V(cx - w, sh - h * 0.12), c, wob, thick)
	pen(im, V(cx + w * 0.45, sh + 2), V(cx + w, sh - h * 0.12), c, wob, thick)
	pen(im, V(cx - w * 0.3, hip), V(cx - w * 0.4, top + h), c, wob, thick)
	pen(im, V(cx + w * 0.3, hip), V(cx + w * 0.4, top + h), c, wob, thick)

const W1 := Rect2i(8, 24, 78, 76)
const W2 := Rect2i(90, 24, 78, 76)
const W3 := Rect2i(8, 104, 160, 102)

## "O JOGO QUE NINGUÉM APITOU" (o GAROTO DO PÃO: lápis, traço de criança; desenhou o disco como uma BOLA DE FUTEBOL gigante)
func page_w4(rare: bool) -> Image:
	_seed = 900
	var lap := "d2"
	var im := pg_paper(131, "tr")
	coffee(im, 150, 214, 9.0)
	hand_text(im, "O JOGO QUE NINGUÉM", 84, 3, lap)
	hand_text(im, "APITOU", 84, 12, lap)
	# --- quadro 1: os postes do morro apagando, um por um (TUC TUC TUC), e a caixa-d'água
	if rare:
		fillsoft(im, W1, rect_in(Rect2i(9, 25, 77, 74)), "b3", 0.3)
	for i in 4:
		var px := 18 + i * 17
		var py := 44 + i * 9
		pen(im, V(px, py), V(px, 96), lap, 0.3)
		pen(im, V(px, py), V(px - 5, py), lap, 0.2)
		pen_oval(im, px - 6, py + 2, 2, 2, lap, 0.1)
		if i < 3:
			for k in 4:
				pen(im, V(px - 9 + k, py - 2), V(px - 4 + k, py + 6), "ink", 0.2)
		elif rare:
			fillsoft(im, W1, ell_in(px - 6, py + 2, 2.5, 2.5), "y1", 1.0)
	hand_text(im, "TUC", 30, 30, lap)
	hand_text(im, "TUC", 52, 38, lap)
	hand_text(im, "TUC!", 72, 30, lap)
	pen(im, V(10, 96), V(84, 96), lap, 0.8)
	panel_box(im, W1, lap, 0.9)
	# --- quadro 2: o disco = uma BOLA DE FUTEBOL gigante com perninhas, e o homem de chapéu dando OI com a mão errada
	var bc := V(129, 50)
	if rare:
		fillsoft(im, W2, rect_in(Rect2i(91, 25, 77, 74)), "b3", 0.3)
		marker(im, W2, ell_in(bc.x, bc.y, 20, 20), "white", Vector2i.ZERO)
		for q in [[100, 30], [160, 34], [96, 70], [162, 60]]:
			P(im, q[0], q[1], "y1")
	pen_oval(im, bc.x, bc.y, 20, 20, lap, 0.6)
	for q in [V(0, 0), V(12, -8), V(-12, -8), V(8, 12), V(-9, 11)]:
		var p: Vector2 = bc + q
		pen_poly(im, [p + V(0, -4), p + V(4, -1), p + V(2, 4), p + V(-2, 4), p + V(-4, -1)], lap, true, 0.2)
		fillsoft(im, W2, ell_in(p.x, p.y, 2.5, 2.5), "ink", 0.7)
	for lx in [-12, 12]:
		pen(im, bc + V(lx, 17), bc + V(lx * 1.4, 30), lap, 0.3)
		pen(im, bc + V(lx * 1.4 - 3, 30), bc + V(lx * 1.4 + 3, 30), lap, 0.1)
	# o homenzinho de chapéu e gravata, com a mão virada
	var mx := 152
	pen_oval(im, mx, 70, 4, 4, lap, 0.2)
	pen(im, V(mx - 6, 65), V(mx + 6, 65), lap, 0.1)
	pen_poly(im, [V(mx - 4, 65), V(mx - 3, 60), V(mx + 3, 60), V(mx + 4, 65)], lap, false, 0.1)
	pen(im, V(mx + 1, 60), V(mx + 4, 54), lap, 0.1)
	pen(im, V(mx, 74), V(mx, 86), lap, 0.3)
	pen(im, V(mx, 77), V(mx - 6, 70), lap, 0.2)
	pen_poly(im, [V(mx - 6, 70), V(mx - 8, 66), V(mx - 6, 67), V(mx - 5, 65)], lap, false, 0.1)
	pen(im, V(mx, 86), V(mx - 4, 94), lap, 0.2)
	pen(im, V(mx, 86), V(mx + 4, 94), lap, 0.2)
	if rare:
		marker(im, W2, rect_in(Rect2i(mx - 1, 75, 2, 8)), "r2", Vector2i.ZERO)
		marker(im, W2, rect_in(Rect2i(mx - 4, 60, 8, 5)), "br1", Vector2i.ZERO)
		fillsoft(im, W2, ell_in(mx, 70, 3.5, 3.5), "sk2", 0.8)
	hand_text(im, "OI!", mx - 16, 58, lap)
	pen(im, V(92, 96), V(166, 96), lap, 0.8)
	panel_box(im, W2, lap, 0.9)
	# --- quadro 3: o campinho, o vulto grandão batendo nele, a máscara voando, o placar VULTO 1 x 0 DISCO e
	# o próprio garoto atrás do alambrado com o saco de pão (ele sempre se desenha)
	if rare:
		fillsoft(im, W3, rect_in(Rect2i(9, 160, 159, 45)), "gr2", 0.5)
		fillsoft(im, W3, rect_in(Rect2i(9, 105, 159, 55)), "b3", 0.25)
		marker(im, W3, ell_in(64, 168, 26, 9), "br1", Vector2i.ZERO)
	pen_oval(im, 64, 168, 28, 8, lap, 0.7)
	pen(im, V(12, 160), V(166, 160), lap, 0.6)
	# os 2 gols
	pen_poly(im, [V(14, 176), V(14, 150), V(30, 150), V(30, 176)], lap, false, 0.3)
	pen_poly(im, [V(150, 176), V(150, 150), V(164, 150), V(164, 176)], lap, false, 0.3)
	for k in 3:
		pen(im, V(16 + k * 5, 151), V(16 + k * 5, 175), lap, 0.2)
		pen(im, V(152 + k * 5, 151), V(152 + k * 5, 175), lap, 0.2)
	# o placar
	pen_poly(im, [V(22, 109), V(118, 109), V(118, 127), V(22, 127)], lap, true, 0.4)
	if rare:
		marker(im, W3, rect_in(Rect2i(23, 110, 95, 17)), "gr1", Vector2i.ZERO)
	hand_text(im, "VULTO 1 x 0 DISCO", 70, 115, "ink" if not rare else "white")
	# o vulto (grandão: o herói dele) e o homem de chapéu caindo
	if rare:
		fillsoft(im, W3, func(x, y): return ell_in(54, 147, 5, 5).call(x, y) or rect_in(Rect2i(48, 153, 13, 16)).call(x, y), "d2", 0.9)
	vulto_doodle(im, 54, 142, 40, 13, lap, 0.6)
	pen(im, V(67, 150), V(84, 146), lap, 0.3)
	pen_oval(im, 87, 146, 3, 3, lap, 0.2)
	hand_text(im, "POW!", 92, 134, lap)
	# o homem de chapéu de costas no chão, sem a máscara (a cara verde)
	pen_poly(im, [V(96, 172), V(122, 168), V(124, 174), V(98, 178)], lap, true, 0.3)
	pen_oval(im, 128, 168, 5, 5, lap, 0.2)
	if rare:
		fillsoft(im, W3, ell_in(128, 168, 4.5, 4.5), "gr2", 1.0)
	P(im, 127, 167, "y1" if rare else lap)
	# a máscara voando com risquinhos
	pen_oval(im, 128, 140, 5, 6, lap, 0.2)
	pen(im, V(125, 141), V(131, 141), lap, 0.0)
	pen_oval(im, 128, 143, 2, 1, lap, 0.0, 0.0, PI)
	if rare:
		fillsoft(im, W3, ell_in(128, 140, 4.5, 5.5), "sk2", 0.9)
	for k in 3:
		pen(im, V(118 - k * 3, 146 + k * 3), V(122 - k * 3, 144 + k * 3), lap, 0.0)
	hand_text(im, "FWIP", 146, 132, lap)
	# o disco-bola indo embora lá no alto
	pen_oval(im, 150, 116, 6, 6, lap, 0.2)
	pen(im, V(140, 124), V(146, 119), lap, 0.2)
	pen(im, V(136, 126), V(141, 122), lap, 0.2)
	# ele mesmo atrás do alambrado, com o saco de pão
	for k in 6:
		pen(im, V(12 + k * 6, 184), V(18 + k * 6, 204), lap, 0.1)
		pen(im, V(18 + k * 6, 184), V(12 + k * 6, 204), lap, 0.1)
	pen_oval(im, 26, 190, 4, 4, lap, 0.2)
	pen(im, V(22, 186), V(30, 186), lap, 0.1)
	pen_poly(im, [V(32, 194), V(40, 194), V(40, 204), V(32, 204)], lap, true, 0.2)
	if rare:
		fillsoft(im, W3, rect_in(Rect2i(33, 195, 7, 9)), "br3", 1.0)
		fillsoft(im, W3, rect_in(Rect2i(22, 185, 9, 2)), "r2", 1.0)
	hand_text(im, "EU", 26, 176, lap)
	if rare:
		for q in [[20, 112], [140, 108], [112, 122], [16, 136]]:
			pmap(im, q[0] - 1, q[1] - 1, [".#.", "###", ".#."], {"#": "y1"})
	panel_box(im, W3, lap, 0.9)
	esconderijo_stamp(im, 158, 219)
	# assinatura de criança: o nome em letra de forma torta
	hand_text(im, "ASS: EU", 40, 214, lap)
	if rare:
		gold_seal(im, 154, 40)
	return im

## "A CIDADE DESENHOU": a última página, a 7 mãos (6 testemunhas + o Capivarão). Cada um desenhou o vulto de um jeito.
const CF_SMALL := [Rect2i(8, 22, 51, 54), Rect2i(63, 22, 51, 54), Rect2i(118, 22, 50, 54),
	Rect2i(8, 80, 51, 54), Rect2i(63, 80, 51, 54), Rect2i(118, 80, 50, 54)]
const CF_WIDE := Rect2i(8, 138, 160, 70)

func page_final() -> Image:
	_seed = 1300
	var im := pg_paper(171, "bl")
	coffee(im, 156, 12, 7.0)
	hand_text(im, "A CIDADE DESENHOU", 88, 6, "ink")
	# 1) o GAROTO DO PÃO (lápis): o vulto ALTO, comprido demais, de braço erguido
	var r: Rect2i = CF_SMALL[0]
	vulto_doodle(im, r.position.x + 25, r.position.y + 8, 42, 7, "d2", 0.7)
	hand_text(im, "!", r.position.x + 42, r.position.y + 6, "d2")
	panel_box(im, r, "d2", 0.9)
	# 2) SEU AMADEU (caneta azul, firme): o vulto BAIXINHO e largo, no balcão do boteco com o copo
	r = CF_SMALL[1]
	pen(im, V(r.position.x + 3, r.position.y + 40), V(r.end.x - 3, r.position.y + 40), "b1", 0.2)
	pen(im, V(r.position.x + 3, r.position.y + 43), V(r.end.x - 3, r.position.y + 43), "b1", 0.2)
	vulto_doodle(im, r.position.x + 20, r.position.y + 22, 18, 12, "b1", 0.3)
	pen_poly(im, [V(r.position.x + 38, r.position.y + 30), V(r.position.x + 44, r.position.y + 30), V(r.position.x + 43, r.position.y + 40), V(r.position.x + 39, r.position.y + 40)], "b1", true, 0.1)
	pen(im, V(r.position.x + 39, r.position.y + 33), V(r.position.x + 43, r.position.y + 33), "b2", 0.0)
	panel_box(im, r, "b1", 0.4)
	# 3) o VENDEDOR DE ESPETINHO (caneta vermelha): o vulto GORDO, redondo, com um espetinho e a fumaça
	r = CF_SMALL[2]
	pen_oval(im, r.position.x + 24, r.position.y + 34, 14, 13, "r1", 0.4)
	vulto_doodle(im, r.position.x + 24, r.position.y + 8, 14, 10, "r1", 0.4)
	pen(im, V(r.position.x + 38, r.position.y + 30), V(r.position.x + 46, r.position.y + 18), "r1", 0.1)
	for k in 3:
		pen_oval(im, r.position.x + 44 - k, r.position.y + 21 + k * 2, 1, 1, "r1", 0.0)
	pen_oval(im, r.position.x + 44, r.position.y + 10, 3, 2, "r2", 0.3, PI, TAU)
	pen(im, V(r.position.x + 18, r.position.y + 47), V(r.position.x + 16, r.position.y + 51), "r1", 0.1)
	pen(im, V(r.position.x + 30, r.position.y + 47), V(r.position.x + 32, r.position.y + 51), "r1", 0.1)
	panel_box(im, r, "r1", 0.5)
	# 4) SEU TIÃO (canetão preto): o vulto como uma SOMBRA no muro, embaixo do poste, só os 2 olhos brancos
	r = CF_SMALL[3]
	pen(im, V(r.position.x + 8, r.position.y + 50), V(r.position.x + 8, r.position.y + 6), "ink", 0.1, 2)
	pen(im, V(r.position.x + 8, r.position.y + 6), V(r.position.x + 15, r.position.y + 6), "ink", 0.1, 2)
	hatch(im, Rect2i(r.position.x + 12, r.position.y + 8, 8, 40), func(x, y): return absf(x - (r.position.x + 15) - (y - r.position.y - 8) * 0.0) < (y - r.position.y - 6) * 0.25, "g2", 2, 1)
	vulto_doodle(im, r.position.x + 32, r.position.y + 12, 38, 10, "ink", 0.3, true, true)
	pen(im, V(r.position.x + 3, r.position.y + 50), V(r.end.x - 3, r.position.y + 50), "ink", 0.3)
	panel_box(im, r, "ink", 0.3)
	# 5) DONA GILDA (caneta roxa, traço caprichado): o vulto com ORELHAS DE GATO grandes e o rabo
	r = CF_SMALL[4]
	var gx := r.position.x + 24
	var gy := r.position.y + 14
	pen_oval(im, gx, gy + 6, 6, 6, "p1", 0.1)
	pen_poly(im, [V(gx - 6, gy + 3), V(gx - 8, gy - 8), V(gx - 1, gy)], "p1", false, 0.1)
	pen_poly(im, [V(gx + 6, gy + 3), V(gx + 8, gy - 8), V(gx + 1, gy)], "p1", false, 0.1)
	pen(im, V(gx - 3, gy + 6), V(gx - 1, gy + 6), "p1", 0.0)
	pen(im, V(gx + 1, gy + 6), V(gx + 3, gy + 6), "p1", 0.0)
	pen_poly(im, [V(gx - 5, gy + 12), V(gx - 7, gy + 30), V(gx + 7, gy + 30), V(gx + 5, gy + 12)], "p1", false, 0.1)
	pen(im, V(gx - 3, gy + 30), V(gx - 4, gy + 38), "p1", 0.1)
	pen(im, V(gx + 3, gy + 30), V(gx + 4, gy + 38), "p1", 0.1)
	pen_poly(im, [V(gx + 7, gy + 26), V(gx + 14, gy + 24), V(gx + 17, gy + 16), V(gx + 15, gy + 10)], "p1", false, 0.1)
	for q in [[r.position.x + 6, r.position.y + 8], [r.position.x + 44, r.position.y + 40], [r.position.x + 8, r.position.y + 44]]:
		pen(im, V(q[0] - 2, q[1]), V(q[0] + 2, q[1]), "p2", 0.0)
		pen(im, V(q[0], q[1] - 2), V(q[0], q[1] + 2), "p2", 0.0)
	panel_box(im, r, "p1", 0.2)
	# 6) o CAPIVARÃO (desenhou com a luva: traço grosso marrom, torto, e as marcas da luva)
	r = CF_SMALL[5]
	vulto_doodle(im, r.position.x + 22, r.position.y + 12, 34, 11, "br1", 1.6, true, false, 2)
	for q in [[r.position.x + 40, r.position.y + 12], [r.position.x + 8, r.position.y + 44], [r.position.x + 41, r.position.y + 42]]:
		L.ellipse(im, q[0], q[1], 3.5, 3.0, "br2")
		for k in 3:
			P(im, int(q[0]) - 2 + k * 2, int(q[1]) - 4, "br2")
	pen_poly(im, [Vector2(r.position) + V(1, 2), Vector2(r.end.x, r.position.y) + V(-2, -1), Vector2(r.end) + V(1, -3), Vector2(r.position.x, r.end.y) + V(3, 0)], "br1", true, 1.2, 2)
	# 7) o último quadro: DONA NEIDE (lápis de cor, da janela dela): o campinho de MANHÃ CEDO, o CÍRCULO QUEIMADO na
	# grama e as crianças jogando bola dentro dele, como se fosse o círculo central. Ninguém mais.
	r = CF_WIDE
	var inside := rect_in(Rect2i(r.position.x + 1, r.position.y + 1, r.size.x - 1, r.size.y - 1))
	fillsoft(im, r, func(x, y): return inside.call(x, y) and y < r.position.y + 22, "b3", 0.45)
	fillsoft(im, r, func(x, y): return inside.call(x, y) and y >= r.position.y + 22 and y < r.position.y + 26, "y1", 0.5)
	# o sol nascendo atrás do morro e o morro com a caixa-d'água
	fillsoft(im, r, ell_in(r.position.x + 120, r.position.y + 20, 8, 8), "y1", 0.9)
	pen_oval(im, r.position.x + 120, r.position.y + 20, 8, 8, "y0", 0.2, PI, TAU)
	var hp := []
	for i in 17:
		var x := r.position.x + 1 + i * 10.0
		hp.append(V(x, r.position.y + 24 - 10.0 * exp(-pow((x - r.position.x - 110.0) / 40.0, 2.0)) - 3.0 * exp(-pow((x - r.position.x - 20.0) / 30.0, 2.0))))
	pen_poly(im, hp, "gr1", false, 0.2)
	fillsoft(im, r, func(x, y): return inside.call(x, y) and y > r.position.y + 26, "gr2", 0.55)
	pen(im, V(r.position.x + 1, r.position.y + 26), V(r.end.x - 1, r.position.y + 26), "g1", 0.2)
	# o círculo queimado (marrom escuro) e as crianças correndo atrás da bola dentro dele
	var cc := V(r.position.x + 80, r.position.y + 50)
	fillsoft(im, r, func(x, y): var e := Vector2((x - cc.x) / 52.0, (y - cc.y) / 13.0).length(); return e > 0.86 and e < 1.08, "br1", 0.9)
	pen_oval(im, cc.x, cc.y, 54, 14, "br0", 0.3)
	pen_oval(im, cc.x, cc.y, 45, 11, "br1", 0.3)
	for k in 4:
		var kx := cc.x - 30 + k * 18
		var ky := cc.y - 4 + (k % 2) * 6
		pen_oval(im, kx, ky - 7, 2, 2, "d2", 0.0)
		pen(im, V(kx, ky - 5), V(kx, ky + 1), ["r1", "b1", "y0", "p1"][k], 0.0)
		pen(im, V(kx - 1, ky - 5), V(kx - 1, ky - 1), ["r1", "b1", "y0", "p1"][k], 0.0)
		pen(im, V(kx, ky + 1), V(kx - 2, ky + 5), "d2", 0.0)
		pen(im, V(kx, ky + 1), V(kx + 2, ky + 5), "d2", 0.0)
	pen_oval(im, cc.x + 6, cc.y + 6, 2, 2, "ink", 0.0)
	P(im, int(cc.x) + 6, int(cc.y) + 6, "white")
	# os 2 gols e o alambrado
	for gx2 in [r.position.x + 10, r.end.x - 22]:
		pen_poly(im, [V(gx2, r.position.y + 52), V(gx2, r.position.y + 36), V(gx2 + 12, r.position.y + 36), V(gx2 + 12, r.position.y + 52)], "g1", false, 0.1)
	pen(im, V(r.position.x + 2, r.end.y - 6), V(r.end.x - 2, r.end.y - 6), "g1", 0.2)
	panel_box(im, r, "g0", 0.2)
	# as 7 assinaturas na fileira de baixo (cada mão de um jeito) e o carimbo do Esconderijo
	hand_text(im, "EU", 16, 214, "d2")
	signature(im, 28, 213, "b1")
	signature(im, 62, 216, "r1")
	pen_poly(im, [V(96, 216), V(100, 212), V(104, 218), V(108, 212)], "ink", false, 0.1, 2)
	signature(im, 112, 213, "p1")
	L.ellipse(im, 21, 224, 3.5, 3.0, "br2")
	signature(im, 30, 223, "g0")
	esconderijo_stamp(im, 156, 221)
	return im

func make_comics() -> void:
	var common := "176x232. Desenhar a 1x (ou 2x inteiro) no álbum; título, desenhista e legenda completos [ROT] a UI escreve fora da página (na página só o título à mão, a assinatura e o carimbo do Esconderijo)."
	save_sheet("comic_w4", "chave_mundial/comic/comic_w4.png", [page_w4(false)], 0.0,
		{"note": "Fase 10c1: página 4 do álbum, do VISITANTE, 'O JOGO QUE NINGUÉM APITOU' (o GAROTO DO PÃO, a lápis, traço de criança). 1) os postes do morro apagando um por um, TUC TUC TUC!; 2) o disco desenhado como uma BOLA DE FUTEBOL GIGANTE de perninhas e o homenzinho de chapéu dando OI! com a mão virada; 3) o campinho com os 2 gols, o placar VULTO 1 x 0 DISCO, o vulto grandão (o herói dele) dando o POW!, o homem de chapéu no chão com a cara verde, a máscara voando (FWIP), o disco-bola indo embora e ele mesmo atrás do alambrado com o saco de pão (EU). Assinatura 'ASS: EU', canto dobrado, mancha de café. " + common})
	save_sheet("comic_w4_rare", "chave_mundial/comic/comic_w4_rare.png", [page_w4(true)], 0.0,
		{"note": "Fase 10c1: VERSÃO RARA (desafio): a mesma página colorida a lápis de cor (céu azul, a bola branca, a lâmpada que sobrou amarela, gravata vermelha, grama verde, o círculo marrom, a cara verde, o placar verde com letra branca, o saco de pão), com ESTRELINHAS amarelas e o SELO DOURADO DO GATO. " + common})
	save_sheet("comic_final", "chave_mundial/comic/comic_final.png", [page_final()], 0.0,
		{"panels": 7, "note": "Fase 10c1: a ÚLTIMA PÁGINA do álbum, 'A CIDADE DESENHOU', a 7 mãos, sem versão rara (fica sempre por último). 6 quadrinhos, cada um com um traço e um vulto diferente: o garoto do pão (lápis, o vulto ALTO), Seu Amadeu (caneta azul, BAIXINHO no balcão com o copo), o vendedor de espetinho (caneta vermelha, GORDO com o espetinho), Seu Tião (canetão, uma SOMBRA no muro com 2 olhos brancos), Dona Gilda (caneta roxa caprichada, com ORELHAS DE GATO e o rabo) e o Capivarão (traço grosso marrom torto e as marcas da luva: 'desenhei com a luva'). Último quadro, largo, da DONA NEIDE a lápis de cor, da janela dela: o campinho de MANHÃ CEDO, o sol atrás do morro, o CÍRCULO QUEIMADO na grama e 4 crianças jogando bola dentro dele como se fosse o círculo central; ninguém mais. As 7 assinaturas embaixo e o carimbo do Esconderijo. Nada revela quem é o vulto. Legenda [ROT comic_final_caption]. " + common})

# ================================================================== 9. CARIMBO FIM DA LENDA (na capa)
const STAMP_W := 96
const STAMP_H := 46

func make_stamp() -> void:
	var flat: Image = L.blank(STAMP_W, STAMP_H)
	L.R(flat, 0, 0, STAMP_W, STAMP_H, "r2")
	L.R(flat, 2, 2, STAMP_W - 4, STAMP_H - 4, Color(0, 0, 0, 0))
	L.R(flat, 4, 4, STAMP_W - 8, STAMP_H - 8, "r2")
	L.R(flat, 5, 5, STAMP_W - 10, STAMP_H - 10, Color(0, 0, 0, 0))
	L.text_center(flat, "FIM DA", STAMP_W / 2, 8, "r2", 2)
	L.text_center(flat, "LENDA", STAMP_W / 2, 25, "r2", 2)
	# tinta falhada do carimbo
	for y in STAMP_H:
		for x in STAMP_W:
			if flat.get_pixel(x, y).a > 0.0 and (hsh(x, y, 77) < 0.07 or (hsh(x / 3, y / 2, 78) < 0.05)):
				flat.set_pixel(x, y, Color(0, 0, 0, 0))
	cat_stamp(flat, 8, 8, "r2")
	cat_stamp(flat, STAMP_W - 13, 33, "r2")
	# inclinado: cisalhamento de 1 px a cada 8 (sem girar pixels)
	var im: Image = L.blank(STAMP_W + 14, STAMP_H + 6)
	for y in STAMP_H:
		for x in STAMP_W:
			var c := flat.get_pixel(x, y)
			if c.a > 0.0:
				im.set_pixel(x + (STAMP_H - y) / 6, y + 3, c)
	var cover := load_png(OUT + "chave_mundial/comic/comic_world_cover.png")
	var pos := Vector2i(30, 156)
	var bad := 0
	for y in im.get_height():
		for x in im.get_width():
			if im.get_pixel(x, y).a > 0.0:
				var q := pos + Vector2i(x, y)
				if q.x >= cover.get_width() or q.y >= cover.get_height() or cover.get_pixel(q.x, q.y).a == 0.0:
					bad += 1
	CHECKS.append("carimbo FIM DA LENDA em %s na capa: %d px fora da capa" % [pos, bad])
	save_sheet("comic_cover_stamp_fim", "chave_mundial/comic/comic_cover_stamp_fim.png", [im], 0.0, {"cover_pos": [pos.x, pos.y]})
	META["comic_cover_stamp_fim"]["note"] = "Fase 10c1: o carimbo FIM DA LENDA (cover_stamp fim_da_lenda) de tinta vermelha falhada, borda dupla, 2 gatinhos, torto. Desenhar POR CIMA da capa comic_world_cover na posição cover_pos (30,156) da capa (na metade de baixo, livre da etiqueta e do gato), só com night_final.won >= 1. O texto está na arte (é carimbo, em 2 linhas); comic_cover_stamp_text [ROT] serve de leitura/legenda. 110x52."
	var cv: Image = cover.duplicate()
	blit(cv, im, pos.x, pos.y)
	COMPOS["cover"] = cv

# ================================================================== 10. CARTÃO CAPÍTULO FINAL (final_card_disco)
func make_card() -> void:
	var w := 300
	var h := 160
	var im: Image = L.blank(w, h)
	# moldura de madeira e a cortiça
	L.R(im, 0, 0, w, h, "ink")
	for y in range(1, h - 1):
		for x in range(1, w - 1):
			var edge := mini(mini(x - 1, w - 2 - x), mini(y - 1, h - 2 - y))
			if edge < 4:
				P(im, x, y, "br3" if edge == 0 and (x + y) % 2 == 0 else ("br2" if edge < 2 else "br1"))
			else:
				var c := rampc(["br1", "br2", "br3"], 1.0 + hsh(x, y, 21) * 0.9, x, y)
				if hsh(x, y, 22) < 0.05:
					c = "br0"
				P(im, x, y, c)
	# a plaquinha creme do título (a UI escreve world_final_card / _sub nela)
	var lr := Rect2i(10, 10, 136, 30)
	L.R(im, lr.position.x - 1, lr.position.y - 1, lr.size.x + 2, lr.size.y + 2, "ink")
	L.R(im, lr.position.x, lr.position.y, lr.size.x, lr.size.y, "cream")
	L.R(im, lr.position.x, lr.position.y, lr.size.x, 1, "white")
	L.R(im, lr.position.x, lr.end.y - 1, lr.size.x, 1, "g3")
	for x in range(lr.position.x + 1, lr.end.x + 2):
		shd(im, x, lr.end.y + 1, -1)
	tack(im, lr.position.x + lr.size.x / 2, lr.position.y - 1, "r2")
	# o recorte de jornal (manchete só em barras: o texto de verdade é do jogo)
	var nr := Rect2i(14, 52, 70, 92)
	paper(im, nr, "g3")
	L.R(im, nr.position.x + 4, nr.position.y + 5, nr.size.x - 8, 5, "d2")
	L.text(im, "BREJO", nr.position.x + 5, nr.position.y + 13, "ink", 1)
	for k in 11:
		var lw := nr.size.x - 10 - int(hsh(k, 3, 9) * 14)
		L.R(im, nr.position.x + 5, nr.position.y + 26 + k * 5, lw, 1, "g1")
	L.R(im, nr.position.x + 40, nr.position.y + 26, 24, 18, "g1")   # a foto borrada da notícia
	L.ellipse(im, nr.position.x + 52, nr.position.y + 32, 7.0, 2.0, "g2")
	tack(im, nr.position.x + nr.size.x / 2, nr.position.y + 2, "y1")
	# a foto (polaroide) do campinho de noite, com a luz verde e o disco
	var fr := Rect2i(96, 74, 64, 64)
	L.R(im, fr.position.x - 1, fr.position.y - 1, fr.size.x + 2, fr.size.y + 2, "ink")
	L.R(im, fr.position.x, fr.position.y, fr.size.x, fr.size.y, "white")
	var photo: Image = COMPOS["luta"].get_region(Rect2i(160, 56, 320, 240))
	var ph: Image = photo.duplicate()
	ph.resize(56, 42, Image.INTERPOLATE_NEAREST)
	var dsc: Image = disc_img(0).get_region(Rect2i(24, 10, 128, 40))
	dsc.resize(22, 7, Image.INTERPOLATE_NEAREST)
	blit(ph, dsc, 17, 2)
	blit(im, ph, fr.position.x + 4, fr.position.y + 4)
	L.text_center(im, "???", fr.position.x + fr.size.x / 2, fr.position.y + 50, "b1", 1)
	tack(im, fr.position.x + fr.size.x / 2, fr.position.y + 1, "b2")
	# o desenho do disco (o papel grande, a caneta azul do Esconderijo)
	var dr := Rect2i(172, 14, 116, 96)
	paper(im, dr, "cream")
	var sv := _seed
	_seed = 2100
	var dc := V(dr.position.x + 58, dr.position.y + 34)
	pen_oval(im, dc.x, dc.y, 40, 8, "b1", 0.4)
	pen_oval(im, dc.x, dc.y - 6, 14, 10, "b1", 0.3, PI, TAU)
	for k in 7:
		pen_oval(im, dc.x - 30 + k * 10, dc.y + 1, 1, 1, "b2", 0.0)
	for k in 5:
		pen(im, V(dc.x - 8 + k * 4, dc.y + 9), V(dc.x - 34 + k * 17, dr.end.y - 16), "b2", 0.3)
	pen_oval(im, dc.x, dr.end.y - 14, 34, 5, "b1", 0.4)
	pen(im, V(dc.x + 2, dc.y - 16), V(dc.x + 6, dc.y - 26), "b1", 0.1)
	pen_oval(im, dc.x + 6, dc.y - 27, 1, 1, "b1", 0.0)
	hand_text(im, "?", dc.x + 46, dc.y - 18, "r1")
	hand_text(im, "?", dc.x - 48, dc.y - 12, "r1")
	pen_oval(im, dc.x, dc.y, 46, 13, "r1", 0.9)   # rodeado de caneta vermelha
	_seed = sv
	tack(im, dr.position.x + 8, dr.position.y + 3, "r2")
	tack(im, dr.end.x - 8, dr.position.y + 3, "r2")
	# o bilhete amarelo do Capivarão com o gato carimbado
	var br := Rect2i(206, 118, 36, 30)
	L.R(im, br.position.x - 1, br.position.y - 1, br.size.x + 2, br.size.y + 2, "ink")
	L.R(im, br.position.x, br.position.y, br.size.x, br.size.y, "y1")
	L.R(im, br.position.x, br.end.y - 3, br.size.x, 3, "y0")
	for k in 3:
		L.R(im, br.position.x + 4, br.position.y + 6 + k * 5, 22 - k * 5, 1, "br1")
	cat_stamp(im, br.end.x - 9, br.end.y - 10, "r1")
	tack(im, br.position.x + br.size.x / 2, br.position.y + 1, "gr2")
	# o barbante vermelho ligando o jornal, a foto e o desenho (e o bilhete)
	for seg in [[V(49, 54), V(128, 75)], [V(128, 75), V(180, 17)], [V(128, 75), V(224, 119)]]:
		var a: Vector2 = seg[0]
		var b: Vector2 = seg[1]
		var pts := []
		for i in 25:
			var t := i / 24.0
			pts.append(a.lerp(b, t) + V(0, 6.0 * 4.0 * t * (1.0 - t)))
		curve(im, pts, "r2")
	save_sheet("final_card_disco", "chave_mundial/final_card_disco.png", [im], 0.0,
		{"label_rect": [lr.position.x, lr.position.y, lr.size.x, lr.size.y],
		"note": "Fase 10c1: CARTÃO CAPÍTULO FINAL do Esconderijo (card.art final_card_disco), 300x160 como o quadro da chave (ui_world_bracket): o QUADRO DE CORTIÇA com moldura de madeira, o recorte de jornal do BREJO, a polaroide do campinho de noite (luz verde e o disco, '???'), o DESENHO DO DISCO em caneta azul rodeado de vermelho, o bilhete amarelo do Capivarão com o gato, as tachinhas e o BARBANTE VERMELHO ligando tudo. A plaquinha creme em label_rect fica EM BRANCO: a UI escreve world_final_card (CAPÍTULO FINAL) e world_final_card_sub nela, texto escuro. Trancado (world_final_lock): a UI põe o cadeado de sempre por cima."})

func tack(im: Image, x: int, y: int, c: String) -> void:
	L.ellipse(im, x + 0.5, y + 0.5, 2.5, 2.5, "ink")
	L.ellipse(im, x + 0.5, y + 0.5, 1.6, 1.6, c)
	P(im, x - 1, y - 1, "white")
	shd(im, x + 2, y + 3, -1)
	shd(im, x + 3, y + 2, -1)

func paper(im: Image, r: Rect2i, c: String) -> void:
	for x in range(r.position.x + 2, r.end.x + 2):
		shd(im, x, r.end.y + 1, -1)
	for y in range(r.position.y + 2, r.end.y + 2):
		shd(im, r.end.x + 1, y, -1)
	L.R(im, r.position.x, r.position.y, r.size.x, r.size.y, c)
	L.R(im, r.position.x, r.position.y, r.size.x, 1, "white")
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			if hsh(x, y, 31) < 0.04:
				P(im, x, y, "g3" if c == "cream" else "g2")

# ================================================================== 11. MARCO DO MENU: o placar do Brejo (placar_brejo)
const MENU_SIZE := Vector2i(70, 50)
const BAND_Y1 := 112
var MENU_WALL: Image

func luz_menu(x: int, y: int) -> int:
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

func menu_placar(pos: Vector2i) -> Image:
	var w := MENU_SIZE.x
	var h := MENU_SIZE.y
	var obj: Image = L.blank(w, h)
	var br := Rect2i(2, 12, w - 4, 34)
	L.R(obj, br.position.x, br.position.y, br.size.x, br.size.y, "gr0")
	for y in range(br.position.y, br.end.y):
		for x in range(br.position.x, br.end.x):
			P(obj, x, y, rampc(["gr0", "gr1"], 0.6 + hsh(x / 3, y, 1) * 0.6, x, y))
	L.R(obj, br.position.x, br.position.y, br.size.x, 1, "gr2")
	L.R(obj, br.position.x + 2, br.position.y + 2, br.size.x - 4, 1, "cream")
	L.R(obj, br.position.x + 2, br.end.y - 3, br.size.x - 4, 1, "cream")
	L.text_center(obj, "BREJO", w / 2, br.position.y + 5, "cream", 1)
	L.text(obj, "0 x 0", br.position.x + 5, br.position.y + 18, "y1", 1)
	# o ??? riscado e o gato desenhado de giz no lugar
	var qx := br.position.x + 36
	L.text(obj, "???", qx, br.position.y + 18, "g2", 1)
	L.line(obj, qx - 1, br.position.y + 24, qx + 17, br.position.y + 18, "r2")
	L.line(obj, qx - 1, br.position.y + 19, qx + 17, br.position.y + 25, "r2")
	pmap(obj, br.end.x - 14, br.position.y + 14, [
		"#...#.",
		"##.##.",
		"#####.",
		"#.#.#.",
		"#####.",
		".###..",
	], {"#": "white"})
	P(obj, br.end.x - 13, br.position.y + 21, "white")
	# o desgaste da tinta
	for y in range(br.position.y, br.end.y):
		for x in range(br.position.x, br.end.x):
			if hsh(x, y, 15) < 0.04:
				shd(obj, x, y, -1)
	var ob := ol(obj)
	var im: Image = L.blank(w, h)
	pmap(im, w / 2 - 1, 0, [".#.", "#G#", ".#."], {"#": "ink", "G": "g2"})
	curve(im, [V(w / 2, 2), V(10, 12)], "br2")
	curve(im, [V(w / 2, 2), V(w - 11, 12)], "br2")
	blit(im, ob, 0, 0)
	for y in h:
		for x in w:
			if ob.get_pixel(x, y).a > 0.0:
				im.set_pixel(x, y, L.shade(im.get_pixel(x, y), -mini(1, luz_menu(pos.x + x, pos.y + y))))
	# a sombra do placar na parede
	var wall := load_png(OUT + "menu/menu_parede.png")
	for y in h:
		for x in w:
			if im.get_pixel(x, y).a == 0.0 and x >= 3 and y >= 15 and ob.get_pixel(x - 3, y - 3).a > 0.0 and bayer(x, y) < 0.6:
				im.set_pixel(x, y, L.shade(wall.get_pixel(pos.x + x, pos.y + y), -1))
	return im

func make_menu() -> void:
	var wall := load_png(OUT + "menu/menu_parede.png")
	var pj: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(OUT + "menu/parede.json"))
	var rects := []
	for lay in pj.layers:
		var li := load_png(R + str(lay.file).replace("res://", ""))
		rects.append(Rect2i(int(lay.pos[0]), int(lay.pos[1]), li.get_width(), li.get_height()))
		wall.blend_rect(li, Rect2i(Vector2i.ZERO, li.get_size()), Vector2i(int(lay.pos[0]), int(lay.pos[1])))
	var pos := Vector2i(-1, -1)
	var cands := [Vector2i(536, 278), Vector2i(548, 282), Vector2i(520, 286), Vector2i(560, 272)]
	for cnd in cands:
		var pr := Rect2i(cnd, MENU_SIZE)
		var ok := pr.end.y <= 348 and pr.end.x <= 636 and not Rect2i(226, 156, 188, 128).grow(2).intersects(pr)
		for rr in rects:
			if (rr as Rect2i).grow(2).intersects(pr):
				ok = false
		if ok:
			pos = cnd
			break
	if pos.x < 0:
		pos = cands[0]
		CHECKS.append("menu: placar_brejo SEM LUGAR LIVRE (usado o 1º candidato)")
	var it := menu_placar(pos)
	save_sheet("menu_item_placar_brejo", "menu/menu_item_placar_brejo.png", [it], 0.0,
		{"pos": [pos.x, pos.y], "parede_id": "placar_brejo", "requires": {"black_cat_world_final_won": true},
		"note": "Fase 10c1: marco do menu (camada placar_brejo da assets/sprites/menu/parede.json, A REGISTRAR pelo UI/UX; o requires aqui é sugestão: night_final.won >= 1). O PLACAR PINTADO do Brejo F.C. pendurado num prego por um arame em V: BREJO / 0 x 0, o ??? RISCADO em vermelho e um GATO desenhado de giz no lugar; sombra na parede. %dx%d em (%d,%d): no canto de baixo à direita, à direita do cartaz do Apagão e embaixo dos recortes do Vale e do vulto, 2 px de folga de tudo, fora da coluna dos botões." % [MENU_SIZE.x, MENU_SIZE.y, pos.x, pos.y]})
	CHECKS.append("menu: placar_brejo %s em %s" % [MENU_SIZE, pos])
	wall.blend_rect(it, Rect2i(Vector2i.ZERO, it.get_size()), pos)
	MENU_WALL = wall

# ================================================================== MARCAÇÃO do Visitante (se a folha do Artista ainda não existir)
func visitante_marca() -> Image:
	var im: Image = L.blank(128, 136)
	var ox := 64 - 45
	var oy := 130 - 118
	var s: Image = L.blank(90, 124)
	cap(s, V(50, 82), V(56, 100), 5.0, "d1")
	cap(s, V(56, 100), V(54, 112), 4.0, "d1")
	L.ellipse(s, 52.0, 115.5, 8.0, 3.0, "ink")
	cap(s, V(48, 54), V(42, 64), 3.5, "cream")
	cap(s, V(42, 64), V(32, 56), 3.5, "cream")
	L.ellipse(s, 29.0, 54.0, 4.5, 4.5, "sk1")
	L.ellipse(s, 44.0, 64.0, 11.0, 18.0, "cream")
	L.R(s, 35, 52, 2, 13, "r2")
	cap(s, V(40, 80), V(30, 98), 5.5, "b2")
	cap(s, V(30, 98), V(32, 112), 4.0, "d2")
	L.ellipse(s, 25.0, 115.5, 9.0, 3.0, "br1")
	L.ellipse(s, 38.0, 38.0, 9.0, 10.0, "sk2")
	cap(s, V(38, 54), V(28, 62), 4.0, "cream")
	cap(s, V(28, 62), V(18, 52), 4.0, "cream")
	L.ellipse(s, 15.0, 50.0, 5.0, 5.0, "sk1")
	vol_shade(s)
	L.R(s, 31, 35, 3, 2, "ink")
	L.R(s, 25, 26, 27, 2, "ink")
	L.R(s, 26, 26, 25, 1, "br2")
	L.R(s, 30, 16, 17, 10, "ink")
	L.R(s, 31, 17, 15, 9, "br1")
	L.line(s, 41, 16, 45, 5, "g2")
	L.ellipse(s, 45.0, 4.0, 2.0, 2.0, "gr3")
	blit(im, ol(s), ox, oy)
	return im

# ================================================================== PRANCHA
func titulo(im: Image, s: String, x: int, y: int) -> void:
	L.text(im, s, x, y, "y1", 2, "ink")

func sub(im: Image, s: String, x: int, y: int) -> void:
	L.text(im, s, x, y, "y0", 1)

func nota(im: Image, s: String, x: int, y: int) -> void:
	L.text(im, s, x, y, "g3", 1)

func feet_shadow(im: Image, c: int) -> void:
	for yy in range(316, 321):
		for xx in range(c - 18, c + 19):
			if Vector2((xx - c) / 18.0, (yy - 318) / 2.5).length() <= 1.0 and (xx + yy) % 2 == 0:
				shd(im, xx, yy, -2)

## monta a tela na ordem do jogo. o: {bg, postes, neide, refl, circ, cone, disc:[pos], esc, crowd, front, ropes, f, chars, vis_pos}
func compose(o: Dictionary) -> Image:
	var im: Image = (o.bg as Image).duplicate()
	if o.has("postes"):
		blit(im, F["brejo_postes"][o.postes], POSTES_RECT.position.x, POSTES_RECT.position.y)
	if o.has("neide"):
		var m: Dictionary = META["brejo_janela_neide"]
		blit(im, F["brejo_janela_neide"][o.neide], m.pos[0], m.pos[1])
	if o.has("refl"):
		blit(im, F["brejo_refletores"][o.refl], REFL_RECT.position.x, REFL_RECT.position.y)
	if o.has("circ"):
		blit(im, F["brejo_circulo"][o.circ], CIRC_RECT.position.x, CIRC_RECT.position.y)
	if o.has("cone"):
		blit(im, F["ufo_cone"][o.cone], CONE_RECT.position.x, CONE_RECT.position.y)
	if o.has("disc"):
		var dp: Vector2i = o.disc
		if o.has("esc"):
			blit(im, F["ufo_escada"][o.esc], dp.x - 7, dp.y + 11)
		blit(im, F["ufo_disco"][o.get("f", 0)], dp.x - DISC_PIV.x, dp.y - DISC_PIV.y)
	var f: int = o.get("f", 0)
	blit(im, F[o.get("crowd", "arena_brejo_crowd_back")][f], 0, CROWD_Y)
	if o.get("chars", false):
		feet_shadow(im, 296)
		blit(im, PLAYER, 296 - 56, 318 - 98)
	if o.has("vis_pos"):
		var vp: Vector2i = o.vis_pos
		if vp.y >= 316:
			feet_shadow(im, vp.x)
		blit(im, VIS, vp.x - 64, vp.y - 130)
	if o.has("mask"):
		var mp: Vector2i = o.mask_pos
		blit(im, F["mascara_solta"][o.mask], mp.x - 10, mp.y - 10)
	blit(im, F[o.get("ropes", "arena_brejo_ropes_side")][0], 0, ROPES_Y)
	blit(im, F[o.get("front", "arena_brejo_crowd_front")][f], 0, FRONT_Y)
	return im

func prancha() -> void:
	var W := 1324
	var im: Image = L.blank(W, 4600)
	im.fill(L.C.d1)
	var X2 := 14 + 640 + 16
	var AC := "arena_brejo_acesa_crowd_back"
	var AF := "arena_brejo_acesa_crowd_front"
	var AR := "arena_brejo_acesa_ropes_side"
	titulo(im, "10C1 - O VISITANTE: O CAMPINHO DO BREJO F.C. E AS PEÇAS (ARTE FINAL PLACEHOLDER)", 14, 10)
	nota(im, "GERADO POR CÓDIGO (tools/art/make_arte_fase10c.gd), SÓ A PALETA DE 45, SEM ALFA PARCIAL NEM MODULATE. IDS EM tools/art/fase10c_pecas.json (O UI/UX REGISTRA NO MANIFEST).", 14, 32)
	nota(im, "REGRA: NA LUTA NADA ANDA (SÓ O PÚBLICO, COMO EM TODA ARENA). AS LUZES SÃO RECORTES NA POSIÇÃO EXATA QUE SÓ TOCAM COM O RELÓGIO PARADO. " + ("O VISITANTE É A FOLHA DO ARTISTA." if VIS_REAL else "O VISITANTE AQUI É SILHUETA DE MARCAÇÃO (O DE VERDADE É DO ARTISTA DE PERSONAGENS)."), 14, 42)
	var y := 62
	titulo(im, "1. A LUTA (arena_brejo_*: ESCURA, CÍRCULO QUEIMADO, DISCO PARADO NO ALTO) E O CAMPINHO ACESO", 14, y)
	y += 24
	sub(im, "A LUTA: AS 4 CAMADAS + ufo_disco EM sky_pos, COM O VULTO E O VISITANTE", 14, y)
	sub(im, "ACESA (arena_brejo_acesa_*): O COMEÇO DA ENTRADA (E1)", X2, y)
	y += 12
	var luta := compose({"bg": COMPOS["luta"], "disc": DISC_SKY, "chars": true, "vis_pos": Vector2i(346, 318)})
	luta.save_png(MOCK + "fase10c_brejo_arena.png")   # a captura em tamanho do jogo (640x360) para mostrar ao dono
	blit(im, luta, 14, y)
	blit(im, compose({"bg": COMPOS["acesa"], "crowd": AC, "front": AF, "ropes": AR, "chars": true}), X2, y)
	y += 366
	sub(im, "A LUTA EM 2X: O DISCO, OS REFLETORES VERDES, A ARQUIBANCADA DE PIJAMA, O ALAMBRADO DO FUNDO", 14, y)
	sub(im, "ACESA EM 2X: O MORRO COM LUZ, OS 6 POSTES, A CAIXA-D'ÁGUA, A JANELA DA DONA NEIDE", X2, y)
	y += 12
	blit(im, scaled(luta.get_region(Rect2i(160, 46, 320, 180)), 2), 14, y)
	blit(im, scaled(compose({"bg": COMPOS["acesa"], "crowd": AC, "front": AF, "ropes": AR}).get_region(Rect2i(320, 46, 320, 180)), 2), X2, y)
	y += 366
	titulo(im, "2. A ENTRADA (4,0 S): O BAIRRO APAGA, O DISCO PINTA O CÍRCULO, ELE DESCE", 14, y)
	y += 24
	var seq := [
		["E1 ACESA", {"bg": COMPOS["acesa"], "crowd": AC, "front": AF, "ropes": AR, "chars": true}],
		["E2 POSTES 3/6 (brejo_postes 3)", {"bg": COMPOS["acesa"], "postes": 3, "neide": 2, "crowd": AC, "front": AF, "ropes": AR, "chars": true}],
		["E2 POSTES 6/6 + NEIDE APAGA", {"bg": COMPOS["acesa"], "postes": 6, "neide": 0, "crowd": AC, "front": AF, "ropes": AR, "chars": true}],
		["E3 REFLETORES (PISCADA)", {"bg": COMPOS["acesa"], "postes": 6, "neide": 0, "refl": 1, "crowd": AC, "front": AF, "ropes": AR, "chars": true}],
		["E4 O DISCO DESCE (escura_bg)", {"bg": COMPOS["escura"], "disc": DISC_LOW, "chars": true}],
		["E5 CONE + CÍRCULO PINTANDO (q1)", {"bg": COMPOS["escura"], "disc": DISC_LOW, "circ": 1, "cone": 0, "chars": true}],
		["E6 ESCADINHA NO CHÃO, ELE DESCE", {"bg": COMPOS["escura"], "disc": DISC_LOW, "esc": 2, "circ": 2, "cone": 0, "chars": true, "vis_pos": Vector2i(326, 302)}],
		["E7/LUTA: DISCO NO ALTO, CÍRCULO QUEIMADO", {"bg": COMPOS["luta"], "disc": DISC_SKY, "f": 1, "chars": true, "vis_pos": Vector2i(346, 318)}],
	]
	for i in seq.size():
		var cx := 14 + (i % 4) * 326
		var cy := y + (i / 4) * 196
		sub(im, seq[i][0], cx, cy)
		blit(im, half(compose(seq[i][1])), cx, cy + 12)
	y += 2 * 196 + 6
	titulo(im, "3. O FIM: K.O. (A MÁSCARA VOA) E A LUZ VOLTA SÓ NA VITÓRIA", 14, y)
	y += 24
	var fim := [
		["K2 A MÁSCARA VOA (mascara_solta)", {"bg": COMPOS["luta"], "disc": DISC_SKY, "chars": true, "mask": 1, "mask_pos": Vector2i(372, 196)}],
		["V5 POSTES VOLTAM (brejo_postes 3)", {"bg": COMPOS["acesa"], "postes": 3, "neide": 0, "circ": 3, "crowd": "arena_brejo_vitoria_crowd_back", "front": AF, "ropes": AR, "chars": true}],
		["V6 A ÚLTIMA LUZ: A JANELA DA NEIDE", {"bg": COMPOS["acesa"], "circ": 3, "crowd": "arena_brejo_vitoria_crowd_back", "f": 1, "front": AF, "ropes": AR, "chars": true}],
		["DERROTA: O BAIRRO CONTINUA APAGADO", {"bg": COMPOS["luta"], "disc": DISC_SKY, "vis_pos": Vector2i(346, 318)}],
	]
	for i in fim.size():
		var cx := 14 + i * 326
		sub(im, fim[i][0], cx, y)
		blit(im, half(compose(fim[i][1])), cx, y + 12)
	y += 196 + 6
	titulo(im, "4. AS PEÇAS DE LUZ E DO DISCO", 14, y)
	y += 24
	sub(im, "brejo_postes (OS 7 QUADROS, RECORTE DO MORRO X 300..620)", 14, y)
	y += 12
	for k in 7:
		var cx := 14 + (k % 4) * 326
		var cy := y + (k / 4) * 166
		sub(im, "QUADRO %d" % k, cx, cy)
		blit(im, F["brejo_postes"][k].get_region(Rect2i(300, 0, 320, 152)), cx, cy + 10)
	sub(im, "brejo_janela_neide (6X): 0 / 1 / 2", 14 + 3 * 326, y + 166)
	for n in 3:
		blit(im, scaled(F["brejo_janela_neide"][n], 6), 14 + 3 * 326 + n * 104, y + 166 + 12)
	y += 2 * 166 + 4
	sub(im, "brejo_refletores (4X, CABEÇA DA ESQUERDA): 0 APAGADO / 1 PISCADA / 2 VERDE", 14, y)
	sub(im, "ufo_disco (3X): QUADRO 0 E 1 (AS LUZINHAS CORREM)", 560, y)
	y += 12
	for n in 3:
		var cell: Image = F["brejo_postes"][6].get_region(Rect2i(0, 0, 60, 48))
		blit(cell, F["brejo_refletores"][n].get_region(Rect2i(0, 0, 60, 48)), 0, 0)
		blit(im, scaled(cell, 4), 14 + n * 176, y)
	var sky: Image = L.blank(DISC_FW, DISC_FH)
	sky.fill(L.C.ink)
	for n in 2:
		var cell: Image = sky.duplicate()
		blit(cell, F["ufo_disco"][n], 0, 0)
		blit(im, scaled(cell, 3), 560, y + n * 186)
	y += 2 * 186 + 6
	sub(im, "ufo_escada (2X): 0 / 1 / 2", 14, y)
	sub(im, "brejo_circulo (1X): 0, 1, 2 PINTANDO / 3 QUEIMADO", 200, y)
	sub(im, "mascara_solta (6X): GIRANDO 0..2 / CAÍDA", 900, y)
	y += 12
	for n in 3:
		var cell: Image = L.blank(14, 172)
		cell.fill(L.C.b0)
		blit(cell, F["ufo_escada"][n], 0, 0)
		blit(im, scaled(cell, 2), 14 + n * 50, y)
	for n in 4:
		var cell: Image = COMPOS["escura"].get_region(CIRC_RECT)
		blit(cell, F["brejo_circulo"][n], 0, 0)
		blit(im, cell, 200 + (n % 2) * 350, y + (n / 2) * 110)
	for n in 4:
		var cell: Image = L.blank(20, 20)
		cell.fill(L.C.gr1)
		blit(cell, F["mascara_solta"][n], 0, 0)
		blit(im, scaled(cell, 6), 900 + (n % 2) * 130, y + (n / 2) * 130)
	y += 350
	sub(im, "ufo_cone: 0 BAIXO / 1 ALTO (SOBRE O _bg ESCURO, COM O DISCO E O CÍRCULO ACESO), 1/2", 14, y)
	y += 12
	for n in 2:
		var dp := DISC_LOW if n == 0 else DISC_SKY
		blit(im, half(compose({"bg": COMPOS["escura"], "disc": dp, "circ": 2, "cone": n})), 14 + n * 326, y)
	y += 186
	titulo(im, "5. ÍCONES, PRÊMIOS, ÁLBUM, CAPA, CARTÃO E MENU", 14, y)
	y += 24
	sub(im, "adv_borracha (6X): 16 E 9", 14, y)
	sub(im, "ESTILO world_disco (6X)", 230, y)
	sub(im, "TROFÉU bola_brejo (5X): NORMAL E RARO", 380, y)
	y += 12
	for q in [["adv_borracha", 14], ["adv_borracha_9", 130], ["icon_style_world_disco", 230]]:
		var src: Image = F[q[0]][0]
		var cell: Image = L.blank(src.get_width(), src.get_height())
		cell.fill(L.C.d2)
		blit(cell, src, 0, 0)
		blit(im, scaled(cell, 6), q[1], y)
	for n in 2:
		var src: Image = F["trophy_final_bola_rare" if n else "trophy_final_bola"][0]
		var cell: Image = L.blank(64, 38)
		cell.fill(L.C.br0)
		blit(cell, src, 10, 7)
		blit(im, scaled(cell, 5), 380 + n * 340, y)
	y += 200
	sub(im, "comic_w4 / comic_w4_rare / comic_final (1X)", 14, y)
	sub(im, "CAPA COM O CARIMBO FIM DA LENDA", 14 + 3 * 186, y)
	sub(im, "final_card_disco (300X160, 1X)", 14 + 4 * 186, y)
	y += 12
	blit(im, F["comic_w4"][0], 14, y)
	blit(im, F["comic_w4_rare"][0], 14 + 186, y)
	blit(im, F["comic_final"][0], 14 + 2 * 186, y)
	blit(im, COMPOS["cover"], 14 + 3 * 186, y)
	blit(im, F["final_card_disco"][0], 14 + 4 * 186, y)
	y += 240
	sub(im, "comic_final EM 2X", 14, y)
	sub(im, "comic_w4_rare EM 2X", 14 + 370, y)
	sub(im, "final_card_disco EM 2X", 14 + 740, y)
	y += 12
	blit(im, scaled(F["comic_final"][0], 2), 14, y)
	blit(im, scaled(F["comic_w4_rare"][0], 2), 14 + 370, y)
	blit(im, scaled(F["final_card_disco"][0], 2).get_region(Rect2i(0, 0, 560, 320)), 14 + 740, y)
	y += 476
	sub(im, "MARCO DO MENU: A PAREDE COM TODAS AS CAMADAS E O PLACAR DO BREJO (placar_brejo)", 14, y)
	sub(im, "EM 3X", X2, y)
	y += 12
	blit(im, MENU_WALL, 14, y)
	var mp: Array = META["menu_item_placar_brejo"].pos
	var mr := Rect2i(clampi(int(mp[0]) - 70, 0, 640 - 214), clampi(int(mp[1]) - 40, 0, 360 - 120), 214, 120)
	blit(im, scaled(MENU_WALL.get_region(mr), 3), X2, y)
	y += 370
	var notes := [
		"CLAREZA: NA LUTA O CENÁRIO É UMA FOTO PARADA. O DISCO FICA NO ALTO, OS POSTES APAGADOS, O CÍRCULO NO CHÃO; SÓ O POVO DE PIJAMA MEXE. O RESULTADO SE LÊ PELA LUZ:",
		"  VITÓRIA = OS POSTES VOLTAM DO CAMPO ATÉ A CAIXA-D'ÁGUA E A JANELA DA DONA NEIDE É A ÚLTIMA; DERROTA = O BAIRRO CONTINUA APAGADO E O DISCO FICA.",
		"ORDEM DAS CAMADAS (DE BAIXO PARA CIMA): _bg (acesa/escura/luta) > brejo_postes > brejo_janela_neide > brejo_refletores > brejo_circulo > ufo_cone > ufo_escada > ufo_disco > crowd_back > LUTADORES > mascara_solta > ropes_side > crowd_front.",
		"AINDA PEDE ARTISTA HUMANO: O DISCO DE PERTO (CÚPULA E CHAPAS), O POVO DE PIJAMA COM ROSTO E GESTO DE VERDADE, OS 7 TRAÇOS DA ÚLTIMA PÁGINA FEITOS À MÃO E A MÁSCARA GIRANDO.",
	]
	for i in notes.size():
		nota(im, notes[i], 14, y + i * 11)
	y += notes.size() * 11 + 10
	var out: Image = im.get_region(Rect2i(0, 0, W, y))
	out.save_png(MOCK + "fase10c_brejo_pecas.png")
	print("prancha: ", W, "x", y)
