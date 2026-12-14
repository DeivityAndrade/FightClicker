extends SceneTree
## Fase 10d (Diretor de Arte): 3 PROPOSTAS da arena secreta do torneio (serve a 10d e a 10e). Só mockup, nada em assets/.
##   A - A CISTERNA SECA (ideia do Roteirista): a cisterna de pedra que abastecia o templo secou; os degraus viraram arquibancada.
##   B - O HANGAR DO DIRIGÍVEL: hangar de arco gigante, dirigível velho estacionado, porta do fundo aberta para o campo.
##   C - O SALÃO NOBRE: salão de baile de um grande hotel fechado na serra; lustres, colunas, galerias, janelões no pôr do sol.
## Cenário em perspectiva de verdade (um ray-caster pequeno de caixas, elipsoides, cilindros e abóbada) e depois tudo é
## quantizado na paleta de 45 com pontilhado Bayer 4x4 (sem alfa parcial, sem modulate, sem cor nova). O ringue, a torcida,
## o urso de referência e os detalhes de humor são desenhados em 2D por cima, no contrato das arenas (HUD y 0..45 ink,
## lona y 262..342, x 104..536 embaixo, pés em y 318, chão livre x 200..440, frente só nos cantos).
## O urso aqui é só RÉGUA DE TAMANHO (em pé, ~128 px): o urso de verdade é do Artista de Personagens.
## Rodar headless de uma pasta temporária com project.godot vazio:
##   godot --headless --path <tmp_vazio> --script <repo>/tools/art/make_mockup_fase10d_arena.gd -- <repo> [A|B|C]

const FOC := 420.0
const XC := 320.0
const VPY := -28.0
const CANVAS_TOP := 262
const CANVAS_BOT := 342
const XL_B := 104
const XR_B := 536
const POST_H := 66
const ROPE_F := [0.30, 0.61, 0.92]
const SKIRT_BOT := 357
const FEET_Y := 318
const PLAYER_X := 286
const BEAR_X := 360

var R := ""
var L
var MOCK := ""
var ONLY := ""
var SEM_URSO := false   # 3º argumento "sem_urso": cena sem o urso-régua (o Artista de Personagens põe o urso de verdade)
## 3º argumento "camadas" (só B): a proposta B APROVADA separada no contrato das arenas (bg / crowd_back / crowd_front /
## ropes_side) em assets/sprites/chave_mundial/hangar/, sem mudar desenho, cor nem luz. Só tira o urso-régua e o item
## "URSO PODE" da lousa (não está em docs/fases/fase10d1-textos.md). Monta fase10d_arena_hangar_final.png com o urso v2
## (recortado de fase10d_urso_v2_hangar.png, do Artista) e a prova lado a lado fase10d_arena_hangar_b_vs_final.png.
var CAMADAS := false
const CROWD_Y := 180
const FRONT_Y := 312
const ROPES_Y := 196
var PLAYER: Image

# ---- cena atual
var YH := 120.0
var CAM := Vector3(0, 5, 0)
var SUN := Vector3(0, 1, 0)
var prims: Array = []
var backdrop: Image
var mat: Callable
var fog_start := 80.0
var fog_end := 260.0
var fog_max := 0.85
var ZB := PackedFloat32Array()
var IB := PackedInt32Array()
var shafts := false
var shaft_k := 0.0
var shaft_max := 150.0

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	R = args[0].replace("\\", "/").trim_suffix("/") + "/"
	if args.size() > 1:
		ONLY = args[1]
	if args.size() > 2 and args[2] == "sem_urso":
		SEM_URSO = true
	if args.size() > 2 and args[2] == "camadas":
		CAMADAS = true
		SEM_URSO = true
		ONLY = "B"
	MOCK = R + "docs/arte/mockups/"
	L = load(R + "tools/art/pixel_lib.gd").new()
	var pim := Image.load_from_file(R + "assets/sprites/fight/fight_player_idle_disc.png")
	pim.convert(Image.FORMAT_RGBA8)
	PLAYER = pim.get_region(Rect2i(0, 0, 112, 104))
	var outs := {}
	for k in ["A", "B", "C"]:
		if ONLY != "" and ONLY != k:
			continue
		var t0 := Time.get_ticks_msec()
		var im: Image
		match k:
			"A": im = scene_cisterna()
			"B": im = scene_hangar()
			"C": im = scene_salao()
		var nome: String = {"A": "a_cisterna", "B": "b_hangar", "C": "c_salao"}[k]
		check_palette(im, k)
		if CAMADAS:
			continue
		if SEM_URSO:
			im.save_png(MOCK + "fase10d_arena_%s_sem_urso.png" % nome)
			print("%s sem urso pronto" % k)
			continue
		im.save_png(MOCK + "fase10d_arena_propostas_%s.png" % nome)
		outs[k] = im
		print("%s pronto em %d ms" % [k, Time.get_ticks_msec() - t0])
	if outs.size() == 3:
		lado_a_lado(outs)
	quit()

# ============================================================== utilidades
func bayer(x: int, y: int) -> float:
	return (L.BAYER[posmod(y, 4)][posmod(x, 4)] + 0.5) / 16.0

func hsh(x: int, y: int, s: int) -> float:
	var h := (x * 73856093) ^ (y * 19349663) ^ (s * 83492791)
	return float(absi(h) % 1000) / 1000.0

func vnoise(x: float, y: float, s: int) -> float:
	var ix := int(floor(x))
	var iy := int(floor(y))
	var fx := x - ix
	var fy := y - iy
	fx = fx * fx * (3.0 - 2.0 * fx)
	fy = fy * fy * (3.0 - 2.0 * fy)
	var a := lerpf(hsh(ix, iy, s), hsh(ix + 1, iy, s), fx)
	var b := lerpf(hsh(ix, iy + 1, s), hsh(ix + 1, iy + 1, s), fx)
	return lerpf(a, b, fy)

func rc(ramp: Array, lv: float, x: int, y: int) -> String:
	lv = clampf(lv, 0.0, ramp.size() - 1.001)
	var i := int(lv)
	return ramp[i + 1] if bayer(x, y) < lv - i else ramp[i]

func P(im: Image, x: int, y: int, c) -> void:
	L.P(im, x, y, c)

func shd(im: Image, x: int, y: int, n: int) -> void:
	if x < 0 or y < 0 or x >= im.get_width() or y >= im.get_height():
		return
	var c := im.get_pixel(x, y)
	if c.a > 0.0:
		im.set_pixel(x, y, L.shade(c, n))

func blit(dst: Image, src: Image, x: int, y: int) -> void:
	dst.blend_rect(src, Rect2i(Vector2i.ZERO, src.get_size()), Vector2i(x, y))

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

func proj(p: Vector3) -> Vector2:
	var z := p.z - CAM.z
	return Vector2(XC + FOC * (p.x - CAM.x) / z, YH - FOC * (p.y - CAM.y) / z)

func pscale(z: float) -> float:
	return FOC / (z - CAM.z)

func kf(y: float) -> float:
	return (y - VPY) / (CANVAS_BOT - VPY)

func x_at(xb: float, y: float) -> float:
	return 320.0 + (xb - 320.0) * kf(y)

func check_palette(im: Image, k: String) -> void:
	var ok := {}
	for n in L.PAL_HEX:
		ok[(L.C[n] as Color).to_html(false)] = true
	var bad := 0
	var hud := 0
	for y in 360:
		for x in 640:
			var c := im.get_pixel(x, y)
			if c.a < 1.0 or not ok.has(c.to_html(false)):
				bad += 1
			if y < 46 and c != L.C.ink:
				hud += 1
	print("%s: px fora da paleta = %d; px fora do ink na faixa do HUD = %d" % [k, bad, hud])

# ============================================================== ray-caster
func reset_scene() -> void:
	prims = []
	shafts = false

func add(pr: Dictionary) -> void:
	pr["id"] = prims.size()
	if not pr.has("cast"):
		pr["cast"] = true
	if not pr.has("edge"):
		pr["edge"] = true
	prims.append(pr)

func box(a: Vector3, b: Vector3, m: String, extra := {}) -> void:
	var pr := {"t": 0, "a": a, "b": b, "m": m}
	pr.merge(extra)
	add(pr)

func ell(c: Vector3, r: Vector3, m: String, extra := {}) -> void:
	var pr := {"t": 1, "c": c, "r": r, "m": m}
	pr.merge(extra)
	add(pr)

func cyl(cx: float, cz: float, rad: float, y0: float, y1: float, m: String, extra := {}) -> void:
	var pr := {"t": 2, "cx": cx, "cz": cz, "rad": rad, "y0": y0, "y1": y1, "m": m}
	pr.merge(extra)
	add(pr)

func vault(cx: float, cy: float, rad: float, z0: float, z1: float, m: String, extra := {}) -> void:
	var pr := {"t": 3, "cx": cx, "cy": cy, "rad": rad, "z0": z0, "z1": z1, "m": m}
	pr.merge(extra)
	add(pr)

func corners(pr: Dictionary) -> Array:
	var a: Vector3
	var b: Vector3
	match int(pr.t):
		0:
			a = pr.a
			b = pr.b
		1:
			a = (pr.c as Vector3) - (pr.r as Vector3)
			b = (pr.c as Vector3) + (pr.r as Vector3)
		2:
			a = Vector3(pr.cx - pr.rad, pr.y0, pr.cz - pr.rad)
			b = Vector3(pr.cx + pr.rad, pr.y1, pr.cz + pr.rad)
		_:
			return []
	var out := []
	for i in 8:
		out.append(Vector3(a.x if i & 1 == 0 else b.x, a.y if i & 2 == 0 else b.y, a.z if i & 4 == 0 else b.z))
	return out

func finalize() -> void:
	for pr in prims:
		var cs := corners(pr)
		var full := cs.is_empty()
		var mn := Vector2(INF, INF)
		var mx := Vector2(-INF, -INF)
		for c in cs:
			if (c as Vector3).z - CAM.z < 0.3:
				full = true
				break
			var s := proj(c)
			mn = mn.min(s)
			mx = mx.max(s)
		if full:
			pr["sb"] = Rect2(-10, -10, 700, 400)
		else:
			pr["sb"] = Rect2(mn - Vector2(2, 2), mx - mn + Vector2(4, 4))

## devolve [t, normal] ou []
func hit(pr: Dictionary, o: Vector3, d: Vector3) -> Array:
	match int(pr.t):
		0:
			var a: Vector3 = pr.a
			var b: Vector3 = pr.b
			var tmin := -INF
			var tmax := INF
			var nmin := Vector3.ZERO
			for i in 3:
				var di: float = d[i]
				var oi: float = o[i]
				if absf(di) < 1e-9:
					if oi < a[i] or oi > b[i]:
						return []
					continue
				var t1: float = (a[i] - oi) / di
				var t2: float = (b[i] - oi) / di
				var sgn := -1.0
				if t1 > t2:
					var tt := t1
					t1 = t2
					t2 = tt
					sgn = 1.0
				if t1 > tmin:
					tmin = t1
					nmin = Vector3.ZERO
					nmin[i] = sgn
				if t2 < tmax:
					tmax = t2
				if tmin > tmax:
					return []
			if tmin < 0.002:
				return []
			if pr.has("hole") and (pr.hole as Callable).call(o + d * tmin):
				return []
			return [tmin, nmin]
		1:
			var c: Vector3 = pr.c
			var r: Vector3 = pr.r
			var oo := (o - c) / r
			var dd := d / r
			var A := dd.dot(dd)
			var B := 2.0 * oo.dot(dd)
			var C := oo.dot(oo) - 1.0
			var disc := B * B - 4.0 * A * C
			if disc < 0.0:
				return []
			var t := (-B - sqrt(disc)) / (2.0 * A)
			if t < 0.002:
				return []
			var p := o + d * t
			return [t, ((p - c) / (r * r)).normalized()]
		2:
			var ox: float = o.x - pr.cx
			var oz: float = o.z - pr.cz
			var A2 := d.x * d.x + d.z * d.z
			var best := INF
			var nn := Vector3.ZERO
			if A2 > 1e-9:
				var B2 := 2.0 * (ox * d.x + oz * d.z)
				var C2: float = ox * ox + oz * oz - pr.rad * pr.rad
				var disc2 := B2 * B2 - 4.0 * A2 * C2
				if disc2 >= 0.0:
					var t := (-B2 - sqrt(disc2)) / (2.0 * A2)
					var yy := o.y + d.y * t
					if t > 0.002 and yy >= pr.y0 and yy <= pr.y1:
						best = t
						nn = Vector3(ox + d.x * t, 0, oz + d.z * t).normalized()
			if d.y < 0.0 and o.y > pr.y1:
				var t: float = (pr.y1 - o.y) / d.y
				var qx: float = ox + d.x * t
				var qz: float = oz + d.z * t
				if t < best and qx * qx + qz * qz <= pr.rad * pr.rad:
					best = t
					nn = Vector3.UP
			if best == INF:
				return []
			return [best, nn]
		3:
			var ox: float = o.x - pr.cx
			var oy: float = o.y - pr.cy
			var A3 := d.x * d.x + d.y * d.y
			if A3 < 1e-9:
				return []
			var B3 := 2.0 * (ox * d.x + oy * d.y)
			var C3: float = ox * ox + oy * oy - pr.rad * pr.rad
			var disc3 := B3 * B3 - 4.0 * A3 * C3
			if disc3 < 0.0:
				return []
			var t := (-B3 + sqrt(disc3)) / (2.0 * A3)
			if t < 0.002:
				return []
			var p := o + d * t
			if p.y < pr.cy or p.z < pr.z0 or p.z > pr.z1:
				return []
			if pr.has("hole") and (pr.hole as Callable).call(p):
				return []
			return [t, Vector3(pr.cx - p.x, pr.cy - p.y, 0).normalized()]
	return []

func lit_by_sun(p: Vector3, n: Vector3) -> float:
	var lam := n.dot(SUN)
	if lam <= 0.0:
		return 0.0
	var o := p + n * 0.03
	for pr in prims:
		if pr.cast and not hit(pr, o, SUN).is_empty():
			return 0.0
	return lam

func sun_visible(p: Vector3, casters: Array) -> bool:
	for pr in casters:
		if not hit(pr, p, SUN).is_empty():
			return false
	return true

## traça um raio; devolve [cor, t, id]
func trace(o: Vector3, d: Vector3, x: int, y: int, cand: Array, refl := true) -> Array:
	var bt := INF
	var bp: Dictionary = {}
	var bn := Vector3.ZERO
	for pr in cand:
		var h := hit(pr, o, d)
		if not h.is_empty() and float(h[0]) < bt:
			bt = h[0]
			bp = pr
			bn = h[1]
	if bp.is_empty():
		return [backdrop.get_pixel(clampi(x, 0, 639), clampi(y, 0, 359)), INF, -1]
	var p := o + d * bt
	var lam := lit_by_sun(p, bn)
	var res = mat.call(bp.m, p, bn, lam, x, y, d)
	var cname: String
	if res is Array:
		# material espelhado: [cor_base, força] traça o reflexo
		if refl:
			var rd := d.bounce(bn)
			var ry := int(YH - (y - YH))
			var rr := trace(p + bn * 0.02, rd, x, ry, prims, false)
			var rcol: Color = rr[0]
			cname = ""
			var col: Color = L.shade(rcol, -1)
			if bayer(x, y) < float(res[1]):
				col = L.C[res[0]]
			return [col, bt, bp.id]
		cname = res[0]
	else:
		cname = res
	var col2: Color = L.C[cname]
	var fz := clampf((bt * d.z - fog_start) / (fog_end - fog_start), 0.0, 1.0) * fog_max
	if fz > 0.0 and bayer(x + 1, y + 2) < fz:
		col2 = backdrop.get_pixel(x, y)
	return [col2, bt, bp.id]

func render() -> Image:
	finalize()
	var img: Image = L.blank(640, 360)
	img.fill(L.C.ink)
	ZB.resize(640 * 360)
	ZB.fill(1e9)
	IB.resize(640 * 360)
	IB.fill(-1)
	var casters := []
	for pr in prims:
		if pr.cast:
			casters.append(pr)
	for y in range(46, 360):
		var row := []
		for pr in prims:
			var sb: Rect2 = pr.sb
			if y >= sb.position.y and y <= sb.end.y:
				row.append(pr)
		for x in 640:
			var cand := []
			for pr in row:
				var sb: Rect2 = pr.sb
				if x >= sb.position.x and x <= sb.end.x:
					cand.append(pr)
			var d := Vector3((x + 0.5 - XC) / FOC, -(y + 0.5 - YH) / FOC, 1.0)
			var res := trace(CAM, d, x, y, cand)
			var col: Color = res[0]
			if shafts:
				col = shaft_pass(col, d, minf(float(res[1]), shaft_max), x, y, casters)
			img.set_pixel(x, y, col)
			ZB[y * 640 + x] = float(res[1]) * d.z
			IB[y * 640 + x] = int(res[2])
	edges(img)
	return img

func shaft_pass(col: Color, d: Vector3, tmax: float, x: int, y: int, casters: Array) -> Color:
	var acc := 0.0
	var n := 22
	var t := 3.0 + bayer(x, y) * 2.0
	var stp := (tmax - 3.0) / n
	if stp <= 0.0:
		return col
	for i in n:
		var p := CAM + d * t
		if p.y > 0.2 and sun_visible(p, casters):
			acc += stp
		t += stp
	var k := acc * shaft_k
	if k > 0.0 and bayer(x + 2, y + 1) < minf(k, 0.85):
		return L.shade(col, 2 if k > 0.9 and bayer(x, y) < 0.5 else 1)
	return col

func edges(img: Image) -> void:
	var src: Image = img.duplicate()
	for y in range(47, 359):
		for x in range(1, 639):
			var i := y * 640 + x
			var id := IB[i]
			if id < 0 or not prims[id].edge:
				continue
			var z := ZB[i]
			var mark := false
			for j in [i - 1, i + 1, i - 640, i + 640]:
				if IB[j] != id and ZB[j] > z * 1.10 + 0.4:
					mark = true
					break
			if mark:
				img.set_pixel(x, y, L.shade(src.get_pixel(x, y), -2 if z < 30.0 else -1))

# ============================================================== pessoas, urso, ringue
const SHIRTS := [["r1", "r2"], ["b1", "b2"], ["gr1", "gr2"], ["y0", "y1"], ["p0", "p1"], ["g2", "g3"], ["br2", "br3"], ["cream", "white"], ["st1", "st2"], ["r2", "r3"]]
const PANTS := [["b0", "b1"], ["d1", "d2"], ["br0", "br1"], ["g0", "g1"], ["st0", "st1"]]
const SKINS := [["sk0", "sk1"], ["sk1", "sk2"], ["br1", "sk0"], ["br0", "br1"], ["sk1", "sk2"]]
const HAIRS := ["ink", "br0", "d2", "br1", "g2", "ink"]

## pessoa da torcida em escala de profundidade. kind: "stand", "sit" (sentado no degrau), "ledge" (pernas penduradas)
func person(img: Image, X: float, Y: float, Z: float, kind: String, seed_: int, cheer := false) -> void:
	var h := 1.75 * pscale(Z)
	if h < 5.0:
		return
	var base := proj(Vector3(X, Y, Z))
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	var sh: Array = SHIRTS[rng.randi() % SHIRTS.size()]
	var pa: Array = PANTS[rng.randi() % PANTS.size()]
	var sk: Array = SKINS[rng.randi() % SKINS.size()]
	var hair: String = HAIRS[rng.randi() % HAIRS.size()]
	var hat := rng.randf() < 0.18
	var W := int(h * 0.9) + 6
	var H := int(h * 1.5) + 6
	var t: Image = L.blank(W, H)
	var cx := W / 2.0
	var gy := H - 3.0 - (h * 0.32 if kind == "ledge" else 0.0)   # linha do assento/chão dentro do quadro
	var hr := maxf(1.2, h * 0.085)
	var top: float
	if kind == "stand":
		var leg := h * 0.46
		L.R(t, int(cx - h * 0.11), int(gy - leg), maxi(1, int(h * 0.1)), int(leg), pa[0])
		L.R(t, int(cx + h * 0.01), int(gy - leg), maxi(1, int(h * 0.1)), int(leg), pa[1])
		top = gy - leg
	else:
		# sentado: coxa curta para a frente, canela descendo
		var sy := gy
		L.R(t, int(cx - h * 0.13), int(sy - h * 0.06), int(h * 0.26) + 1, maxi(1, int(h * 0.08)), pa[1])
		var shin := h * (0.3 if kind == "ledge" else 0.24)
		L.R(t, int(cx - h * 0.12), int(sy), maxi(1, int(h * 0.09)), int(shin), pa[0])
		L.R(t, int(cx + h * 0.03), int(sy), maxi(1, int(h * 0.09)), int(shin), pa[0])
		L.R(t, int(cx - h * 0.13), int(sy + shin), maxi(1, int(h * 0.1)), maxi(1, int(h * 0.04)), "d1")
		L.R(t, int(cx + h * 0.03), int(sy + shin), maxi(1, int(h * 0.1)), maxi(1, int(h * 0.04)), "d1")
		top = sy - h * 0.04
	var tw := h * 0.28
	var th := h * 0.32
	var ty := top - th
	L.R(t, int(cx - tw / 2), int(ty), maxi(2, int(tw)), int(th) + 1, sh[0])
	L.R(t, int(cx - tw / 2), int(ty), maxi(1, int(tw / 2)), int(th) + 1, sh[1])
	if cheer:
		L.R(t, int(cx - tw / 2) - maxi(1, int(h * 0.07)), int(ty - h * 0.26), maxi(1, int(h * 0.07)), int(h * 0.3), sh[1])
		L.R(t, int(cx + tw / 2), int(ty - h * 0.26), maxi(1, int(h * 0.07)), int(h * 0.3), sh[0])
		L.P(t, int(cx - tw / 2) - 1, int(ty - h * 0.28), sk[1])
		L.P(t, int(cx + tw / 2), int(ty - h * 0.28), sk[1])
	else:
		L.R(t, int(cx - tw / 2) - maxi(1, int(h * 0.06)), int(ty + 1), maxi(1, int(h * 0.06)), int(th * 0.8), sh[1])
		L.R(t, int(cx + tw / 2), int(ty + 1), maxi(1, int(h * 0.06)), int(th * 0.8), sh[0])
	var hy := ty - hr * 0.9
	L.ellipse(t, cx, hy, hr, hr * 1.05, sk[0])
	L.ellipse(t, cx - hr * 0.3, hy - hr * 0.2, hr * 0.6, hr * 0.6, sk[1])
	if hat:
		L.R(t, int(cx - hr), int(hy - hr * 1.1), int(hr * 2) + 1, maxi(1, int(hr * 0.8)), sh[0])
	else:
		L.R(t, int(cx - hr), int(hy - hr * 1.05), int(hr * 2) + 1, maxi(1, int(hr * 0.6)), hair)
	var o := ol(t) if h >= 9.0 else t
	var ox := int(base.x - cx)
	var oy := int(base.y - gy)
	var zt := Z - 0.6
	for yy in H:
		for xx in W:
			var c := o.get_pixel(xx, yy)
			if c.a == 0.0:
				continue
			var px := ox + xx
			var py := oy + yy
			if px < 0 or py < 46 or px >= 640 or py >= 360:
				continue
			if ZB[py * 640 + px] < zt:
				continue
			img.set_pixel(px, py, c)

## urso de referência, em pé (o "aviso" antes da patada), virado para a esquerda. pivô nos pés.
func bear() -> Image:
	var W := 110
	var H := 140
	var b: Image = L.blank(W, H)
	var fx := 55.0
	var fy := 134.0
	var V := func(x: float, y: float) -> Vector2: return Vector2(fx + x, fy + y)
	var fur := "br1"
	# pernas
	for s in [-1, 1]:
		var hip: Vector2 = V.call(7.0 * s + 1, -44.0)
		var ft: Vector2 = V.call(9.0 * s, -5.0)
		for i in 21:
			var p := hip.lerp(ft, i / 20.0)
			L.ellipse(b, p.x, p.y, 8.5, 6, fur)
		L.ellipse(b, ft.x - 3, ft.y + 1, 10, 5, fur)
	# tronco
	L.ellipse(b, fx + 1, fy - 70, 24, 33, fur)
	L.ellipse(b, fx - 1, fy - 92, 25, 16, fur)
	# braços erguidos (aviso: EM PÉ)
	var arms := [[V.call(-16, -94), V.call(-30, -108), V.call(-26, -124)], [V.call(17, -94), V.call(25, -112), V.call(16, -127)]]
	for a in arms:
		for seg in 2:
			for i in 13:
				var p: Vector2 = (a[seg] as Vector2).lerp(a[seg + 1], i / 12.0)
				L.ellipse(b, p.x, p.y, 7, 7, fur)
		var paw: Vector2 = a[2]
		L.ellipse(b, paw.x, paw.y, 7.5, 6.5, fur)
	# cabeça (perfil 3/4 para a esquerda)
	var hc: Vector2 = V.call(-6, -110)
	L.ellipse(b, hc.x, hc.y, 13, 12, fur)
	L.ellipse(b, hc.x + 6, hc.y - 11, 4.5, 4.5, fur)
	L.ellipse(b, hc.x - 5, hc.y - 12, 4.5, 4.5, fur)
	L.ellipse(b, hc.x - 13, hc.y + 4, 8, 6, "br2")
	# sombreamento por volume (luz de cima/esquerda) e pelo
	var ref: Image = b.duplicate()
	for y in H:
		for x in W:
			if ref.get_pixel(x, y).a == 0.0:
				continue
			var c := ref.get_pixel(x, y)
			var dl := 0
			for k in range(1, 4):
				if x - k < 0 or y - k < 0 or ref.get_pixel(x - k, y - k).a == 0.0:
					dl = k
					break
			var dr := 0
			for k in range(1, 5):
				if x + k >= W or y + k >= H or ref.get_pixel(x + k, y + k).a == 0.0:
					dr = k
					break
			if dl == 1 or (dl == 2 and bayer(x, y) < 0.5):
				b.set_pixel(x, y, L.shade(c, 1))
			elif dr > 0 and (dr <= 2 or (dr <= 4 and bayer(x, y) < 0.5)):
				b.set_pixel(x, y, L.shade(c, -1))
			elif hsh(x, y / 3, 7) > 0.86:
				b.set_pixel(x, y, L.shade(c, -1))
			elif hsh(x, y / 2, 9) > 0.92:
				b.set_pixel(x, y, L.shade(c, 1))
	# barriga mais clara
	for y in range(int(fy - 86), int(fy - 48)):
		for x in range(int(fx - 12), int(fx + 10)):
			if Vector2((x - fx + 1) / 12.0, (y - fy + 66) / 18.0).length() < 1.0 and b.get_pixel(x, y).a > 0.0 and bayer(x, y) < 0.55:
				P(b, x, y, "br2")
	# calção vermelho (ele) com faixa branca
	for y in range(int(fy - 52), int(fy - 33)):
		for x in range(int(fx - 22), int(fx + 24)):
			if b.get_pixel(x, y).a == 0.0:
				continue
			var lv := 2.0 if x < fx - 8 else (1.0 if x > fx + 12 else 1.5)
			P(b, x, y, rc(["r0", "r1", "r2", "r3"], lv + (0.6 if y < fy - 49 else 0.0), x, y))
	L.R(b, int(fx - 21), int(fy - 52), 44, 2, "white")
	L.R(b, int(fx + 16), int(fy - 50), 2, 17, "white")
	# focinho, nariz, olho, orelha
	L.ellipse(b, hc.x - 14, hc.y + 4, 6, 4.5, "br3")
	L.R(b, int(hc.x - 21), int(hc.y + 1), 4, 3, "ink")
	P(b, int(hc.x - 20), int(hc.y + 1), "g2")
	L.R(b, int(hc.x - 18), int(hc.y + 8), 6, 1, "br0")
	L.R(b, int(hc.x - 8), int(hc.y - 3), 2, 2, "ink")
	P(b, int(hc.x - 8), int(hc.y - 3), "cream")
	L.ellipse(b, hc.x - 5, hc.y - 12, 2, 2, "br0")
	L.ellipse(b, hc.x + 6, hc.y - 11, 2, 2, "br0")
	# garras
	for a in arms:
		var paw: Vector2 = a[2]
		for k in 4:
			L.R(b, int(paw.x - 4 + k * 2.5), int(paw.y - 9), 1, 3, "cream")
	for s in [-1, 1]:
		var ft: Vector2 = V.call(9.0 * s, -5.0)
		for k in 3:
			P(b, int(ft.x - 11 + k * 2), int(ft.y + 3), "cream")
	return ol(b)

func feet_shadow(im: Image, c: int, rx := 18.0) -> void:
	for yy in range(FEET_Y - 3, FEET_Y + 4):
		for xx in range(int(c - rx), int(c + rx) + 1):
			if Vector2((xx - c) / rx, (yy - FEET_Y) / 2.8).length() <= 1.0 and (xx + yy) % 2 == 0:
				shd(im, xx, yy, -2)

func lutadores(img: Image) -> void:
	feet_shadow(img, PLAYER_X)
	feet_shadow(img, BEAR_X, 24.0)
	blit(img, PLAYER, PLAYER_X - 56, FEET_Y - 98)
	if SEM_URSO:
		return
	var b := bear()
	blit(img, b, BEAR_X - 56, FEET_Y - 135)

## ringue no contrato. st: canvas[ramp], canvas_lv, skirt(callable), rope[2 cores], post(callable)
func ring_back(img: Image, st: Dictionary) -> void:
	var cr: Array = st.canvas
	for y in range(CANVAS_TOP, CANVAS_BOT + 1):
		var xl := int(round(x_at(XL_B, y)))
		var xr := int(round(x_at(XR_B, y)))
		for x in range(xl, xr + 1):
			var lv: float = st.canvas_lv + 0.6 * (1.0 - float(y - CANVAS_TOP) / 80.0) - 0.5 * absf(x - 320) / 230.0
			var c := rc(cr, lv, x, y)
			if st.has("canvas_fn"):
				c = (st.canvas_fn as Callable).call(x, y, c)
			P(img, x, y, c)
		P(img, xl, y, "ink")
		P(img, xr, y, "ink")
	L.R(img, int(x_at(XL_B, CANVAS_TOP)), CANVAS_TOP, int(x_at(XR_B, CANVAS_TOP) - x_at(XL_B, CANVAS_TOP)) + 1, 1, "ink")
	(st.skirt as Callable).call(img)
	# postes e cordas de trás
	var h_back := int(round(POST_H * kf(CANVAS_TOP)))
	var xl_t := int(round(x_at(XL_B, CANVAS_TOP)))
	var xr_t := int(round(x_at(XR_B, CANVAS_TOP)))
	for i in 3:
		var yb := CANVAS_TOP - int(round(h_back * ROPE_F[i]))
		var w := xr_t - xl_t
		for x in range(xl_t + 2, xr_t - 1):
			var sag := int(round(2.5 * sin(PI * float(x - xl_t) / w)))
			P(img, x, yb + sag - 1, "ink")
			P(img, x, yb + sag, st.rope[0] if (x / 3) % 2 == 0 or not st.get("twist", false) else st.rope[1])
			P(img, x, yb + sag + 1, st.rope[1])
	(st.post as Callable).call(img, xl_t, CANVAS_TOP, h_back, "b2")
	(st.post as Callable).call(img, xr_t, CANVAS_TOP, h_back, "r2")

func ring_front(img: Image, st: Dictionary) -> void:
	var h_back := int(round(POST_H * kf(CANVAS_TOP)))
	for side in [[XL_B, x_at(XL_B, CANVAS_TOP)], [XR_B, x_at(XR_B, CANVAS_TOP)]]:
		var xf: int = side[0]
		var xb := int(round(float(side[1])))
		for i in 3:
			var yf := CANVAS_BOT - int(round(POST_H * ROPE_F[i]))
			var yb := CANVAS_TOP - int(round(h_back * ROPE_F[i]))
			L.line(img, xf, yf - 1, xb, yb - 1, "ink")
			L.line(img, xf, yf, xb, yb, st.rope[0])
			L.line(img, xf, yf + 1, xb, yb + 1, st.rope[1])
			L.line(img, xf, yf + 2, xb, yb + 1, "ink")
	(st.post as Callable).call(img, XL_B, CANVAS_BOT, POST_H, "y1")
	(st.post as Callable).call(img, XR_B, CANVAS_BOT, POST_H, "y1")

func post_pipe(img: Image, x: int, yb: int, h: int, tape: String, ramp: Array) -> void:
	var w := 5 if h > 60 else 4
	L.R(img, x - w / 2 - 1, yb - h - 1, w + 2, h + 2, "ink")
	for yy in range(yb - h, yb):
		for xx in range(x - w / 2, x - w / 2 + w):
			var u := float(xx - (x - w / 2)) / w
			P(img, xx, yy, ramp[2] if u < 0.35 else (ramp[1] if u < 0.75 else ramp[0]))
	L.R(img, x - w / 2, yb - h, w, 1, ramp[3])
	if tape != "":
		var tr := {"b2": ["b1", "b2"], "r2": ["r1", "r2"], "y1": ["y0", "y1"]}[tape] as Array
		for yy in range(yb - h + 3, yb - h + 3 + h / 3):
			L.R(img, x - w / 2, yy, w, 1, tr[1] if (yy / 2) % 2 == 0 else tr[0])

# ---- placa de regulamento e ficha assinada com a pata (o humor mora aqui)
func paw_print(img: Image, x: int, y: int, c := "br0") -> void:
	L.ellipse(img, x + 3.5, y + 5.5, 3.2, 2.6, c)
	for k in 4:
		L.ellipse(img, x + 0.5 + k * 2.2, y + 1.5 - (1 if k == 1 or k == 2 else 0), 0.9, 1.1, c)

func ficha(img: Image, x: int, y: int) -> void:
	L.R(img, x, y, 32, 28, "ink")
	L.R(img, x + 1, y + 1, 30, 26, "white")
	L.R(img, x + 1, y + 1, 30, 8, "cream")
	L.text(img, "FICHA", x + 2, y + 1, "d2")
	for k in 3:
		L.R(img, x + 3, y + 8 + k * 3, 15 - k * 3, 1, "g2")
	paw_print(img, x + 18, y + 17, "br1")
	L.R(img, x + 3, y + 24, 8, 1, "g2")
	P(img, x + 10, y, "r2")

# ============================================================== A - A CISTERNA SECA
const STEP_H := 1.0
const STEP_D := 1.15
const NSTEP := 9
const CIS_X := 17.5
const CIS_Z := 50.0

func cis_mat(m: String, p: Vector3, n: Vector3, lam: float, x: int, y: int, d: Vector3):
	var STONE := ["d1", "d2", "g0", "g1", "g2", "g3", "cream", "white"]
	match m:
		"step":
			var lv := 2.0 + 3.4 * lam + 0.4 * maxf(0.0, n.y)
			var z := p.z
			# a água velha: faixas escuras (os níveis onde a água parou) e musgo embaixo
			var wl := false
			for lvl in [2.5, 5.0, 7.5]:
				if absf(p.y - lvl) < 0.12 and absf(n.y) < 0.5:
					wl = true
			if wl:
				lv -= 1.3
			if p.y < 3.4 and absf(n.y) < 0.5 and vnoise(p.x * 0.7 + p.z * 0.7, p.y * 1.6, 3) > 0.55 - (3.4 - p.y) * 0.08:
				return rc(["gr0", "gr1", "gr2", "gr3"], 0.8 + 2.0 * lam, x, y)
			if n.y > 0.5 and p.y < 4.6 and vnoise(p.x * 0.5, p.z * 0.5, 5) > 0.62:
				return rc(["gr0", "gr1", "gr2", "gr3"], 1.0 + 2.2 * lam, x, y)
			# juntas das pedras (blocos de 1,6)
			var u := p.z if absf(n.x) > 0.5 else p.x
			var row := int(floor(p.y / STEP_H))
			if absf(n.y) < 0.5 and z < 70.0 and fposmod(u + row * 0.8, 1.6) < 0.08:
				lv -= 1.0
			if n.y > 0.5 and z < 60.0 and fposmod(u + row * 0.7, 2.1) < 0.09:
				lv -= 0.8
			lv += (vnoise(p.x * 2.0 + p.z, p.y * 3.0, 11) - 0.5) * 0.9
			return rc(STONE, lv, x, y)
		"floor":
			# lama seca rachada (Voronoi)
			var q := Vector2(p.x, p.z) * 1.7
			var ci := Vector2i(int(floor(q.x)), int(floor(q.y)))
			var d1 := 9.0
			var d2 := 9.0
			for oy in range(-1, 2):
				for ox in range(-1, 2):
					var cc := ci + Vector2i(ox, oy)
					var fp := Vector2(cc) + Vector2(hsh(cc.x, cc.y, 21), hsh(cc.x, cc.y, 22))
					var dd := q.distance_to(fp)
					if dd < d1:
						d2 = d1
						d1 = dd
					elif dd < d2:
						d2 = dd
			var lv := 1.3 + 2.2 * lam
			if d2 - d1 < 0.07 * (1.0 + p.z / 40.0):
				lv -= 1.1
			elif d2 - d1 < 0.16:
				lv += 0.4
			return rc(["br0", "br1", "br2", "br3", "cream"], lv, x, y)
		"rim":
			return rc(STONE, 2.6 + 3.0 * lam, x, y)
		"aq":
			var lv := 2.2 + 3.2 * lam
			if absf(n.z) > 0.5 and fposmod(p.y, 1.2) < 0.15:
				lv -= 0.8
			lv += (vnoise(p.x, p.y * 2.0, 13) - 0.5) * 0.8
			return rc(STONE, lv, x, y)
		"tree":
			return rc(["gr0", "gr1", "gr2", "gr3"], 0.6 + 2.4 * lam + (vnoise(p.x * 1.5, p.y * 1.5, 4) - 0.5), x, y)
		"trunk":
			return rc(["br0", "br1", "br2"], 0.5 + 1.5 * lam, x, y)
		"roof":
			var lv := 1.0 + 2.6 * lam
			if fposmod(p.x, 0.6) < 0.12:
				lv -= 0.8
			return rc(["r0", "r1", "r2", "r3"], lv, x, y)
		"wall":
			return rc(["g2", "g3", "cream", "white"], 0.6 + 2.6 * lam, x, y)
		"wood":
			var lv := 0.8 + 2.4 * lam
			if fposmod(p.y, 0.45) < 0.07:
				lv -= 0.7
			return rc(["br0", "br1", "br2", "br3", "y0"], lv, x, y)
		"hill":
			return rc(["gr0", "gr1", "gr2", "gr3"], 1.0 + 2.0 * lam, x, y)
	return "g1"

func sky_backdrop(top: Array, lvl0: float, lvl1: float, seed_: int) -> Image:
	var im: Image = L.blank(640, 360)
	im.fill(L.C.ink)
	for y in range(46, 360):
		var t := clampf(float(y - 46) / (YH - 46.0), 0.0, 1.2)
		for x in 640:
			P(im, x, y, rc(top, lvl0 + (lvl1 - lvl0) * pow(t, 1.2), x, y))
	return im

func clouds(im: Image, seed_: int, y0: int, y1: int, n: int, lit: String, mid: String, dark: String) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	for i in n:
		var cx := rng.randf_range(-20, 660)
		var cy := rng.randf_range(y0, y1)
		var w := rng.randf_range(30, 80)
		var blobs := int(w / 9)
		for k in blobs:
			var bx := cx - w / 2 + k * w / blobs + rng.randf_range(-3, 3)
			var br := rng.randf_range(5, 11) * (1.0 - absf(k - blobs / 2.0) / blobs)
			for yy in range(int(cy - br * 1.2), int(cy + 3)):
				for xx in range(int(bx - br), int(bx + br) + 1):
					if Vector2((xx - bx) / br, (yy - cy + br * 0.2) / (br * 0.9)).length() <= 1.0 and yy >= 46:
						var tt := float(yy - (cy - br)) / (br + 3)
						P(im, xx, yy, lit if tt < 0.45 else (mid if tt < 0.8 or bayer(xx, yy) < 0.5 else dark))

func ridge(im: Image, base_y: float, amp: float, fr: float, seed_: int, ramp: Array, lv: float, light_dir := 1.0) -> void:
	for x in 640:
		var h := base_y - amp * (0.6 * vnoise(x * fr, 0.5, seed_) + 0.4 * vnoise(x * fr * 3.1, 2.5, seed_ + 1))
		var slope := (vnoise((x + 1) * fr, 0.5, seed_) - vnoise((x - 1) * fr, 0.5, seed_)) * light_dir
		for y in range(int(h), 360):
			if y < 46:
				continue
			var l := lv + (0.6 if slope > 0.0 else -0.2) * (1.0 if y - h < 14 else 0.5) - (y - h) * 0.01
			P(im, x, y, rc(ramp, l, x, y))

func scene_cisterna() -> Image:
	reset_scene()
	CAM = Vector3(0, 6.5, 0)
	YH = 126.0
	SUN = Vector3(0.55, 0.85, -0.45).normalized()
	fog_start = 70.0
	fog_end = 220.0
	fog_max = 0.7
	mat = cis_mat
	# céu de manhã, serra e (mais perto) os arcos do aqueduto que trazia a água
	backdrop = sky_backdrop(["b1", "b2", "b3", "white"], 0.9, 2.9, 1)
	clouds(backdrop, 7, 58, 92, 7, "white", "b3", "b2")
	ridge(backdrop, 112, 34, 0.012, 31, ["b1", "b2", "b3"], 1.4)
	ridge(backdrop, 126, 26, 0.02, 41, ["gr0", "b1", "b2"], 1.3)
	# chão
	box(Vector3(-CIS_X, -1, -10), Vector3(CIS_X, 0, CIS_Z), "floor", {"cast": false, "edge": false})
	# degraus (arquibancada) nos 3 lados
	for k in NSTEP:
		var yt := (k + 1) * STEP_H
		box(Vector3(-200, -1, -10), Vector3(-(CIS_X + k * STEP_D), yt, 200), "step")
		box(Vector3(CIS_X + k * STEP_D, -1, -10), Vector3(200, yt, 200), "step")
		box(Vector3(-200, -1, CIS_Z + k * STEP_D), Vector3(200, yt, 200), "step")
	var rimy := NSTEP * STEP_H
	# mureta da borda (parapeito) com o vão do bico d'água no meio do fundo
	var zr := CIS_Z + NSTEP * STEP_D
	box(Vector3(-60, rimy, zr), Vector3(-3.2, rimy + 1.1, zr + 0.8), "rim")
	box(Vector3(3.2, rimy, zr), Vector3(60, rimy + 1.1, zr + 0.8), "rim")
	# a bica de pedra do aqueduto (seca) sobre o centro do fundo
	box(Vector3(-1.6, rimy - 1.2, zr - 2.6), Vector3(1.6, rimy + 0.6, zr + 4), "aq")
	# o aqueduto: arcos atravessando o fundo, mais longe
	var arc_hole := func(p: Vector3) -> bool:
		var u := fposmod(p.x + 4.0, 8.0) - 4.0
		var top := rimy + 6.0
		return absf(u) < 2.9 and (p.y < top or Vector2(u, (p.y - top) * 1.0).length() < 2.9)
	box(Vector3(-180, 0, zr + 40), Vector3(180, rimy + 10.0, zr + 42.5), "aq", {"hole": arc_hole})
	box(Vector3(-180, rimy + 10.0, zr + 39.6), Vector3(180, rimy + 10.9, zr + 42.9), "aq")
	box(Vector3(-400, -1, zr + 0.8), Vector3(400, rimy - 0.01, 600), "hill", {"edge": false})
	# casinha da bomba (telhado vermelho) e o caminho do templo, na borda direita
	box(Vector3(30, rimy, zr - 6), Vector3(37, rimy + 3.6, zr - 1), "wall")
	box(Vector3(29.4, rimy + 3.6, zr - 6.6), Vector3(37.6, rimy + 4.1, zr - 0.4), "roof")
	# árvores na borda
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	for i in 30:
		var tx := rng.randf_range(-110, 110)
		if absf(tx) < 30:
			continue
		var tz := rng.randf_range(zr + 4, zr + 36)
		var r := rng.randf_range(2.0, 3.6)
		cyl(tx, tz, 0.35, rimy, rimy + r * 1.4, "trunk")
		ell(Vector3(tx, rimy + r * 1.6, tz), Vector3(r, r * 1.1, r), "tree")
	for side in [-1, 1]:
		for i in 6:
			var tz := 10.0 + i * 9.0 + rng.randf_range(-2, 2)
			var tx: float = side * (CIS_X + NSTEP * STEP_D + 4 + rng.randf_range(0, 6))
			var r := rng.randf_range(2.8, 4.2)
			cyl(tx, tz, 0.4, rimy, rimy + r * 1.3, "trunk")
			ell(Vector3(tx, rimy + r * 1.5, tz), Vector3(r, r * 1.15, r), "tree")
	var img := render()
	# ---- torcida nos degraus (sentada), mais cheia perto do ringue
	var pp := []
	var seed_ := 100
	for k in range(0, NSTEP, 2):
		if k == 0:
			continue
		var yy := (k + 1) * STEP_H
		# laterais
		for side in [-1, 1]:
			var xs: float = side * (CIS_X + k * STEP_D + 0.5)
			var z := 16.0
			while z < CIS_Z + k * STEP_D:
				seed_ += 1
				if vnoise(z * 0.35, k * 2.0 + side * 7.0, 17) > 0.42 and hsh(seed_, k, 3) > 0.2:
					pp.append([xs, yy, z, "sit", seed_])
				z += 1.3 + hsh(seed_, 1, 4) * 0.9
		# fundo
		var x := -(CIS_X + k * STEP_D)
		while x < CIS_X + k * STEP_D:
			seed_ += 1
			if vnoise(x * 0.35, k * 2.0, 19) > 0.45 and hsh(seed_, k, 5) > 0.2 and absf(x) > 2.2:
				pp.append([x, yy, CIS_Z + k * STEP_D + 0.5, "sit", seed_])
			x += 1.3 + hsh(seed_, 2, 4) * 0.9
	# gente de pé na mureta, lá em cima
	var x2 := -40.0
	while x2 < 40.0:
		seed_ += 1
		if hsh(seed_, 9, 9) > 0.55 and absf(x2) > 4:
			pp.append([x2, rimy, zr - 0.3, "stand", seed_])
		x2 += 1.6
	pp.sort_custom(func(a, b): return a[2] > b[2])
	for q in pp:
		person(img, q[0], q[1], q[2], q[3], q[4], hsh(q[4], 3, 3) > 0.8)
	# ---- faixa de pano pendurada na mureta do fundo: TORNEIO DO NÃO CONSTA
	var fa := proj(Vector3(-17.0, rimy + 9.8, zr + 39.9))
	var fb := proj(Vector3(17.0, rimy + 9.8, zr + 39.9))
	var bw := int(fb.x - fa.x)
	var by := int(fa.y)
	L.R(img, int(fa.x), by, bw, 15, "ink")
	for yy in range(by + 1, by + 14):
		for xx in range(int(fa.x) + 1, int(fa.x) + bw - 1):
			P(img, xx, yy, rc(["cream", "white"], 0.6 + 0.3 * sin(xx * 0.25), xx, yy))
	L.R(img, int(fa.x) + 1, by + 13, bw - 2, 1, "g3")
	L.text_center(img, "TORNEIO DO NÃO CONSTA", int(fa.x + bw / 2), by + 4, "r1")
	for e in [int(fa.x), int(fa.x) + bw - 1]:
		L.line(img, e, by, e + (3 if e == int(fa.x) else -3), by - 4, "br1")
	# ---- placa da bica: PROIBIDO MERGULHAR / NÃO TEM ÁGUA
	var pl := proj(Vector3(-1.6, rimy - 3.0, zr - 2.7))
	var px := int(pl.x) - 2
	var py := int(pl.y) - 6
	L.R(img, px - 21, py, 62, 19, "ink")
	L.R(img, px - 20, py + 1, 60, 17, "white")
	L.R(img, px - 20, py + 1, 60, 8, "r2")
	L.text_center(img, "PROIBIDO", px + 10, py + 2, "white")
	L.text_center(img, "MERGULHAR", px + 10, py + 10, "r1")
	var ps := proj(Vector3(-1.5, rimy - 4.9, zr - 2.7))
	L.R(img, int(ps.x) - 1, int(ps.y), 68, 9, "ink")
	L.R(img, int(ps.x), int(ps.y) + 1, 66, 7, "cream")
	L.text(img, "NÃO TEM ÁGUA", int(ps.x) + 1, int(ps.y) + 1, "b1")
	# ---- ringue: lona de lona creme, saia de pedra, cordas de corda de poço, postes de madeira
	var st := {
		"canvas": ["br2", "br3", "cream", "white"], "canvas_lv": 1.6,
		"canvas_fn": func(x: int, y: int, c: String) -> String:
			var e := Vector2((x - 320) / 70.0, (y - 300) / 20.0).length()
			if absf(e - 1.0) < 0.05:
				return "br1"
			return c,
		"skirt": func(im: Image) -> void:
			for y in range(CANVAS_BOT + 1, SKIRT_BOT + 1):
				for x in range(XL_B, XR_B + 1):
					var bx := fposmod(x + (8 if (y - CANVAS_BOT) / 8 % 2 == 1 else 0), 16)
					var c := rc(["g1", "g2", "g3", "cream"], 1.4 - (y - CANVAS_BOT) * 0.06, x, y)
					if bx < 1 or (y - CANVAS_BOT) % 8 == 0:
						c = "g0"
					P(im, x, y, c)
			L.R(im, XL_B, CANVAS_BOT + 1, XR_B - XL_B + 1, 1, "ink"),
		"rope": ["br3", "br2"], "twist": true,
		"post": func(im: Image, x: int, yb: int, h: int, tape: String) -> void:
			post_pipe(im, x, yb, h, tape, ["br0", "br1", "br2", "br3"]),
	}
	ring_back(img, st)
	# banco do córner (madeira) e placa do regulamento
	regulamento(img, 18, 226, "pedra")
	lutadores(img)
	ring_front(img, st)
	banco(img, 556, 340)
	return img

# ============================================================== B - O HANGAR DO DIRIGÍVEL
const HG_R := 27.0
const HG_CY := 2.0
const HG_END := 118.0

func hg_hole(p: Vector3) -> bool:
	var ang := atan2(p.y - HG_CY, p.x)   # 0 = direita, PI = esquerda
	var ai := int(floor(ang / (PI / 16.0)))
	var zi := int(floor(p.z / 9.0))
	var holes := [Vector2i(3, 5), Vector2i(4, 6), Vector2i(5, 4), Vector2i(5, 7), Vector2i(6, 5), Vector2i(7, 6), Vector2i(8, 4), Vector2i(9, 6), Vector2i(10, 5), Vector2i(4, 3)]
	for hh in holes:
		if hh.x == zi and hh.y == ai:
			var fz := fposmod(p.z, 9.0)
			return fz > 1.0 and fz < 8.6 and vnoise(ang * 60.0, p.z * 0.7, 33) > 0.38
	return false

func hg_mat(m: String, p: Vector3, n: Vector3, lam: float, x: int, y: int, d: Vector3):
	var CON := ["ink", "d1", "d2", "g0", "g1", "g2", "g3", "cream"]
	var near_door := clampf((p.z - 30.0) / (HG_END - 30.0), 0.0, 1.0)
	match m:
		"floor":
			var lv := 1.7 + 0.9 * near_door
			if lam > 0.0:
				return rc(["g2", "g3", "cream", "y2", "white"], 1.0 + 2.2 * lam, x, y)
			# o círculo de amarração e as faixas pintadas
			var rr := Vector2(p.x, p.z - 70.0).length()
			if absf(rr - 20.0) < 0.35 or (absf(p.x) < 0.25 and fposmod(p.z, 4.0) < 2.0 and p.z > 20):
				return rc(["br2", "y0", "y1"], 0.6 + near_door * 1.2, x, y)
			if absf(absf(p.x) - 14.0) < 0.2:
				return rc(["br1", "br2", "y0"], 0.5 + near_door, x, y)
			lv += (vnoise(p.x * 0.4, p.z * 0.4, 3) - 0.5) * 0.9
			if vnoise(p.x * 0.9, p.z * 0.9, 8) > 0.78:
				lv -= 0.8
			# reflexo da porta clara no concreto encerado
			if absf(p.x) < 25.0 and bayer(x, y) < near_door * 0.35:
				lv += 1.0
			return rc(CON, lv, x, y)
		"vault":
			var fz := fposmod(p.z, 9.0)
			var ang := atan2(p.y - HG_CY, p.x)
			var lv := 1.6 + 2.0 * near_door + 0.5 * absf(cos(ang))
			if fz < 1.0:
				# a costela de treliça
				var tr := fposmod(ang * 30.0, 1.0)
				lv = 2.4 + 1.6 * near_door
				if fz < 0.25 or fz > 0.8 or tr < 0.18:
					lv -= 1.4
				return rc(["ink", "br0", "br1", "br2", "br3"], lv - 0.6, x, y)
			# chapa ondulada com faixas de ferrugem
			if fposmod(ang * 80.0, 1.0) < 0.3:
				lv -= 0.35
			if vnoise(ang * 2.0, p.z * 0.12, 5) > 0.86 and fposmod(ang * 80.0, 1.0) < 0.5:
				return rc(["br0", "br1", "br2", "br3"], lv - 0.4, x, y)
			return rc(["ink", "d1", "st0", "st1", "st2", "st3"], lv, x, y)
		"wall":
			return rc(["ink", "d1", "st0", "st1", "st2"], 1.2 + near_door * 2.0, x, y)
		"field":
			return rc(["gr0", "gr1", "gr2", "gr3", "y2"], 2.0 + 1.6 * lam + (vnoise(p.x * 0.15, p.z * 0.15, 2) - 0.5), x, y)
		"blimp":
			# tecido prateado: costuras de longitude, faixa vermelha e remendos
			var c: Vector3 = Vector3(-13.0, 10.0, 61.0)
			var q := p - c
			var lon := atan2(q.y, q.x)
			var lv := 1.4 + 1.6 * maxf(0.0, n.y) + 1.2 * maxf(0.0, -n.z) + 0.9 * lam + 0.6 * near_door
			var fl := fposmod(lon * 8.0 / PI, 1.0)
			if fl < 0.08:
				lv -= 0.9
			if absf(q.y + 1.2 + q.x * 0.05) < 0.55:
				return rc(["r0", "r1", "r2", "r3"], lv * 0.9, x, y)
			if vnoise(q.z * 0.3, lon * 3.0, 9) > 0.9:
				return rc(["br2", "br3", "cream", "white"], lv - 0.6, x, y)
			return rc(["d1", "st0", "st1", "st2", "st3", "white"], lv, x, y)
		"gond":
			var lv := 1.0 + 1.2 * maxf(0.0, -n.z) + lam
			if absf(n.x) > 0.5 and fposmod(p.z, 1.2) < 0.7 and p.y > 2.7 and p.y < 3.4:
				return rc(["br3", "y0", "y1"], 0.8, x, y)
			return rc(["ink", "gr0", "gr1", "gr2"], lv, x, y)
		"fin":
			return rc(["d1", "st0", "st1", "st2", "st3"], 1.4 + n.y + lam, x, y)
		"crate":
			var lv := 1.2 + 1.4 * maxf(0.0, -n.z) + 0.8 * maxf(0.0, n.y) + 1.6 * lam
			var u := p.x if absf(n.z) > 0.5 else p.z
			if fposmod(p.y, 0.55) < 0.08 or fposmod(u, 2.0) < 0.12:
				lv -= 0.9
			return rc(["ink", "br0", "br1", "br2", "br3", "y0"], lv, x, y)
		"bag":
			return rc(["br0", "br1", "br2", "br3", "cream"], 1.4 + 1.4 * maxf(0.0, n.y) + 0.8 * maxf(0.0, -n.z) + 1.4 * lam, x, y)
		"tree":
			return rc(["gr0", "gr1", "gr2", "gr3"], 1.4 + 1.4 * lam + (vnoise(p.x, p.y, 4) - 0.5), x, y)
		"mast":
			return rc(["d1", "r0", "r1", "r2", "r3"], 1.2 + 1.4 * maxf(0.0, -n.z) + 1.2 * lam + near_door, x, y)
	return "g1"

func scene_hangar() -> Image:
	reset_scene()
	CAM = Vector3(0, 4.4, 0)
	YH = 150.0
	SUN = Vector3(0.45, 1.0, 0.6).normalized()
	fog_start = 120.0
	fog_end = 420.0
	fog_max = 0.8
	mat = hg_mat
	backdrop = sky_backdrop(["b2", "b3", "white", "y2"], 1.0, 2.6, 2)
	clouds(backdrop, 3, 80, 120, 8, "white", "cream", "b3")
	ridge(backdrop, 142, 22, 0.014, 51, ["b1", "b2", "b3"], 1.6)
	ridge(backdrop, 150, 12, 0.025, 61, ["gr1", "gr2", "gr3"], 1.4)
	box(Vector3(-HG_R - 4, -1, -10), Vector3(HG_R + 4, 0, HG_END), "floor", {"cast": false, "edge": false})
	box(Vector3(-400, -1, HG_END), Vector3(400, -0.05, 900), "field", {"cast": false, "edge": false})
	box(Vector3(-60, -1, -10), Vector3(-HG_R, HG_CY, HG_END), "wall")
	box(Vector3(HG_R, -1, -10), Vector3(60, HG_CY, HG_END), "wall")
	vault(0, HG_CY, HG_R, -10, HG_END, "vault", {"hole": hg_hole, "edge": false})
	# o pórtico da boca: uma costela mais grossa no fim
	vault(0, HG_CY, HG_R - 0.01, HG_END - 1.6, HG_END, "mast", {"cast": false})
	# o dirigível velho
	ell(Vector3(-13.0, 10.0, 61.0), Vector3(7.0, 6.6, 33.0), "blimp")
	box(Vector3(-14.6, 2.2, 50.0), Vector3(-11.4, 3.7, 62.0), "gond")
	box(Vector3(-13.25, 14.0, 84.0), Vector3(-12.75, 19.5, 93.0), "fin")
	box(Vector3(-21.0, 9.75, 84.0), Vector3(-5.0, 10.25, 93.0), "fin")
	# mastro de amarração (o nariz preso nele)
	cyl(-13.0, 27.5, 0.32, 0, 9.6, "wall")
	ell(Vector3(-13.0, 9.8, 27.5), Vector3(0.7, 0.7, 0.7), "mast")
	# caixotes e sacos de lastro (onde a torcida sobe)
	for c in [[-24, 0, 24, 5, 2.4, 4], [-23, 2.4, 25, 3.5, 2.2, 2.6], [-17, 0, 30, 3, 2.0, 3], [18, 0, 22, 5, 2.4, 4.5], [19, 2.4, 23, 3.4, 2.2, 3], [22, 0, 34, 3, 2.2, 3.2], [-25, 0, 44, 4, 2.2, 5], [21, 0, 50, 5, 2.4, 4]]:
		box(Vector3(c[0], c[1], c[2]), Vector3(c[0] + c[3], c[1] + c[4], c[2] + c[5]), "crate")
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for i in 14:
		var sx := rng.randf_range(-13, -8) if i % 2 == 0 else rng.randf_range(9, 14)
		ell(Vector3(sx, 0.35, rng.randf_range(18, 26)), Vector3(0.9, 0.45, 0.6), "bag", {"cast": false})
	# lá fora: árvores no campo
	for i in 18:
		var tx := rng.randf_range(-120, 120)
		var tz := rng.randf_range(150, 320)
		ell(Vector3(tx, 4.5, tz), Vector3(4, 4.5, 4), "tree", {"cast": false})
	shafts = true
	shaft_k = 0.09
	shaft_max = HG_END
	var img := render()
	# ---- torcida: de pé atrás do ringue, sentada nos caixotes, na gôndola
	var pp := []
	var sd := 300
	for row in 4:
		var z := 19.0 + row * 2.2
		var x := -13.0
		while x < 13.0:
			sd += 1
			if hsh(sd, row, 1) > 0.12:
				pp.append([x + hsh(sd, 2, 2) * 0.6, 0.0, z + hsh(sd, 3, 3), "stand", sd, hsh(sd, 4, 4) > 0.75])
			x += 1.05
	for c in [[-24, 4.6, 25, 3.5], [-17, 2.0, 31, 3], [18, 2.4, 22.6, 5], [19, 4.6, 23.6, 3.4], [22, 2.2, 34.3, 3], [-25, 2.2, 44.5, 4], [21, 2.4, 50.5, 5]]:
		var x := float(c[0]) + 0.5
		while x < c[0] + c[3] - 0.3:
			sd += 1
			pp.append([x, c[1], c[2], "ledge", sd, hsh(sd, 5, 5) > 0.7])
			x += 1.0
	for k in 5:
		sd += 1
		pp.append([-11.2, 2.2, 51.0 + k * 2.2, "ledge", sd, false])
	pp.sort_custom(func(a, b): return a[2] > b[2])
	# a torcida vai numa camada própria (mesma ordem e mesmo teste de profundidade: o resultado montado é o mesmo)
	var s0: Image = img.duplicate()
	var ppl := [L.blank(640, 360), L.blank(640, 360)]
	for f in 2:
		for q in pp:
			var cheer: bool = q[5]
			if f == 1 and q[3] == "stand" and hsh(q[4], 7, 7) > 0.55:
				var hq := 1.75 * pscale(q[2])
				var bq := proj(Vector3(q[0], q[1], q[2]))
				if bq.y - hq * 1.4 >= CROWD_Y + 1 and bq.y <= CROWD_Y + 99:
					cheer = not cheer   # quadro 1: quem está inteiro na faixa troca de pose
			person(ppl[f], q[0], q[1], q[2], q[3], q[4], cheer)
	blit(img, ppl[0], 0, 0)
	# o que vai por cima da torcida (cabos, letreiro, ringue de trás, lousa) também numa camada própria
	var ovl: Image = L.blank(640, 360)
	# cabos de amarração do dirigível até o chão
	for e in [[Vector3(-8, 6, 44), Vector3(-3, 0, 40)], [Vector3(-7, 6, 74), Vector3(-1, 0, 78)], [Vector3(-19, 6, 70), Vector3(-23, 0, 72)]]:
		var a := proj(e[0])
		var b := proj(e[1])
		L.line(ovl, int(a.x), int(a.y), int(b.x), int(b.y), "br2")
	# letreiro pintado à mão no pórtico
	var tp := proj(Vector3(0, HG_CY + HG_R - 2.0, HG_END - 1.6))
	L.R(ovl, int(tp.x) - 60, int(tp.y) - 2, 120, 13, "ink")
	L.R(ovl, int(tp.x) - 59, int(tp.y) - 1, 118, 11, "r1")
	L.R(ovl, int(tp.x) - 59, int(tp.y) - 1, 118, 1, "r2")
	L.text_center(ovl, "TORNEIO DO NÃO CONSTA", int(tp.x), int(tp.y) + 1, "cream")
	# ringue: lona prata do próprio envelope (com remendo), saia de sacos de lastro, cordas de amarração
	var st := {
		"canvas": ["st0", "st1", "st2", "st3", "white"], "canvas_lv": 1.7,
		"canvas_fn": func(x: int, y: int, c: String) -> String:
			if x > 452 and x < 478 and y > 326 and y < 338:
				return "st3" if x > 453 and x < 477 and y > 327 and y < 337 else "st1"
			if (x - 320) % 46 == 0 and y > 270:
				return "st1"
			return c,
		"skirt": func(im: Image) -> void:
			for y in range(CANVAS_BOT + 1, SKIRT_BOT + 1):
				for x in range(XL_B, XR_B + 1):
					var r := (y - CANVAS_BOT - 1) / 7
					var bx := fposmod(x + r * 6, 13)
					var vy := (y - CANVAS_BOT - 1) % 7
					var c := rc(["br1", "br2", "br3", "cream"], 2.2 - vy * 0.3 - (0.6 if bx > 10 else 0.0), x, y)
					if bx < 1 or vy == 6:
						c = "br0"
					P(im, x, y, c)
			L.R(im, XL_B, CANVAS_BOT + 1, XR_B - XL_B + 1, 1, "ink"),
		"rope": ["cream", "br3"], "twist": true,
		"post": func(im: Image, x: int, yb: int, h: int, tape: String) -> void:
			post_pipe(im, x, yb, h, tape, ["d1", "st0", "st2", "st3"]),
	}
	ring_back(ovl, st)
	regulamento(ovl, 18, 228, "lousa")
	blit(img, ovl, 0, 0)
	if CAMADAS:
		camadas_hangar(s0, ppl, ovl, st, img)
	lutadores(img)
	ring_front(img, st)
	banco(img, 556, 340)
	return img

## separa a proposta B no contrato das arenas e prova que, montada, fica igual
func camadas_hangar(s0: Image, ppl: Array, ovl: Image, st: Dictionary, antes_lutadores: Image) -> void:
	var OUTD := R + "assets/sprites/chave_mundial/hangar/"
	DirAccess.make_dir_recursive_absolute(OUTD)
	# _bg: cenário + torcida fora da faixa + o que fica por cima da torcida
	var bg: Image = s0.duplicate()
	for y in 360:
		if y >= CROWD_Y and y < CROWD_Y + 100:
			continue
		for x in 640:
			var c: Color = ppl[0].get_pixel(x, y)
			if c.a > 0.0:
				bg.set_pixel(x, y, c)
	blit(bg, ovl, 0, 0)
	# _crowd_back: a torcida da faixa, recortada onde o ringue de trás/lousa/cabos ficam na frente
	var cb := []
	for f in 2:
		var band: Image = L.blank(640, 100)
		for y in 100:
			for x in 640:
				var c: Color = ppl[f].get_pixel(x, CROWD_Y + y)
				if c.a > 0.0 and ovl.get_pixel(x, CROWD_Y + y).a == 0.0:
					band.set_pixel(x, y, c)
		cb.append(band)
	# _ropes_side e _crowd_front
	var rs: Image = L.blank(640, 360)
	ring_front(rs, st)
	var ropes := rs.get_region(Rect2i(0, ROPES_Y, 640, SKIRT_BOT - ROPES_Y))
	var fr: Image = L.blank(640, 360)
	banco(fr, 556, 340)
	var front := fr.get_region(Rect2i(0, FRONT_Y, 640, 48))
	# conferências
	var out_ropes := 0
	for y in 360:
		for x in 640:
			if rs.get_pixel(x, y).a > 0.0 and (y < ROPES_Y or y >= SKIRT_BOT):
				out_ropes += 1
			if fr.get_pixel(x, y).a > 0.0 and (y < FRONT_Y or (x >= 138 and x <= 502)):
				out_ropes += 1
	print("camadas: px de cordas/frente fora do lugar = %d" % out_ropes)
	var mid := 0
	for y in ropes.get_height():
		for x in range(200, 441):
			if ropes.get_pixel(x, y).a > 0.0:
				mid += 1
	print("camadas: cordas no chão livre x 200..440 = %d" % mid)
	var hud := 0
	for y in 46:
		for x in 640:
			if bg.get_pixel(x, y) != L.C.ink:
				hud += 1
	print("camadas: px fora do ink na faixa do HUD = %d" % hud)
	for pair in [["bg", bg], ["crowd_back q0", cb[0]], ["crowd_back q1", cb[1]], ["ropes_side", ropes], ["crowd_front", front]]:
		check_palette_layer(pair[1], pair[0])
	# grava
	bg.save_png(OUTD + "arena_hangar_bg.png")
	strip2(cb[0], cb[1]).save_png(OUTD + "arena_hangar_crowd_back.png")
	strip2(front, front).save_png(OUTD + "arena_hangar_crowd_front.png")
	ropes.save_png(OUTD + "arena_hangar_ropes_side.png")
	# prova 1: bg + crowd_back == a cena antes dos lutadores, pixel a pixel
	var comp: Image = bg.duplicate()
	blit(comp, cb[0], 0, CROWD_Y)
	print("camadas: bg+crowd_back x cena original (antes dos lutadores): px diferentes = %d" % diff_count(comp, antes_lutadores))
	# montagem final na ordem do jogo: bg, crowd_back, sombras, lutadores, ropes_side, crowd_front
	lutadores(comp)
	var ref_sem := Image.load_from_file(MOCK + "fase10d_arena_b_hangar_sem_urso.png")
	ref_sem.convert(Image.FORMAT_RGBA8)
	var urso := Image.load_from_file(MOCK + "fase10d_urso_v2_hangar.png")
	urso.convert(Image.FORMAT_RGBA8)
	# o urso v2 = o que o Artista pintou por cima do fundo sem urso
	var bb := Rect2i()
	var first := true
	for y in 360:
		for x in 640:
			var c := urso.get_pixel(x, y)
			if c != ref_sem.get_pixel(x, y):
				comp.set_pixel(x, y, c)
				if first:
					bb = Rect2i(x, y, 1, 1)
					first = false
				else:
					bb = bb.expand(Vector2i(x, y)).expand(Vector2i(x + 1, y + 1))
	print("camadas: urso v2 recortado em ", bb)
	blit(comp, ropes, 0, ROPES_Y)
	blit(comp, front, 0, FRONT_Y)
	check_palette(comp, "final")
	comp.save_png(MOCK + "fase10d_arena_hangar_final.png")
	# prova 2: lado a lado com a proposta B e o mapa do que mudou
	var refb := Image.load_from_file(MOCK + "fase10d_arena_propostas_b_hangar.png")
	refb.convert(Image.FORMAT_RGBA8)
	var dm: Image = L.blank(640, 360)
	var nd := 0
	for y in 360:
		for x in 640:
			var a := refb.get_pixel(x, y)
			var b := comp.get_pixel(x, y)
			if a != b:
				nd += 1
				dm.set_pixel(x, y, L.C.r3)
			else:
				dm.set_pixel(x, y, L.shade(L.shade(a, -2), -1))
	print("camadas: final x proposta B: px diferentes = %d (o urso trocado e a lousa sem URSO PODE)" % nd)
	var W := 640 * 3 + 16 * 4
	var sheet: Image = L.blank(W, 360 + 64)
	sheet.fill(L.C.d1)
	L.text(sheet, "10D - HANGAR: PROPOSTA B APROVADA x FINAL EM CAMADAS (MESMO DESENHO, MESMA LUZ)", 16, 10, "y1", 2)
	var cap := [["PROPOSTA B (APROVADA)", refb], ["FINAL: BG + CROWD_BACK + LUTADORES + ROPES_SIDE + CROWD_FRONT", comp], ["O QUE MUDOU (VERMELHO): SÓ O URSO E A LOUSA", dm]]
	for i in 3:
		var x0 := 16 + i * (640 + 16)
		L.R(sheet, x0 - 1, 37, 642, 362, "ink")
		blit(sheet, cap[i][1], x0, 38)
		L.text(sheet, cap[i][0], x0, 38 + 360 + 8, "cream")
	sheet.save_png(MOCK + "fase10d_arena_hangar_b_vs_final.png")

func strip2(a: Image, b: Image) -> Image:
	var s2: Image = L.blank(a.get_width() * 2, a.get_height())
	s2.blit_rect(a, Rect2i(Vector2i.ZERO, a.get_size()), Vector2i.ZERO)
	s2.blit_rect(b, Rect2i(Vector2i.ZERO, b.get_size()), Vector2i(a.get_width(), 0))
	return s2

func diff_count(a: Image, b: Image) -> int:
	var n := 0
	for y in 360:
		for x in 640:
			if a.get_pixel(x, y) != b.get_pixel(x, y):
				n += 1
	return n

func check_palette_layer(im: Image, nome: String) -> void:
	var ok := {}
	for n in L.PAL_HEX:
		ok[(L.C[n] as Color).to_html(false)] = true
	var bad := 0
	for y in im.get_height():
		for x in im.get_width():
			var c := im.get_pixel(x, y)
			if c.a > 0.0 and (c.a < 1.0 or not ok.has(c.to_html(false))):
				bad += 1
	print("camadas: %s px fora da paleta ou com alfa parcial = %d" % [nome, bad])

# ============================================================== C - O SALÃO NOBRE
const SL_W := 16.0
const SL_H := 17.0
const SL_END := 92.0
const BAL_Y := 6.2

func sl_win_hole(p: Vector3) -> bool:
	# janelões em arco na parede do fundo
	var u := fposmod(p.x + 4.5, 9.0) - 4.5
	if absf(p.x) > 13.6:
		return false
	var top := 10.5
	if absf(u) < 2.8 and p.y > 1.2 and (p.y < top or Vector2(u, p.y - top).length() < 2.8):
		# caixilhos
		if absf(u) < 0.12 or fposmod(p.y - 1.2, 2.4) < 0.14:
			return false
		return true
	return false

func sl_mat(m: String, p: Vector3, n: Vector3, lam: float, x: int, y: int, d: Vector3):
	match m:
		"floor":
			# parquet em espinha de peixe, encerado: reflete os janelões
			var u := p.x * 1.6
			var v := p.z * 1.6
			var cell := int(floor((u + v) * 0.5)) + int(floor((u - v) * 0.5))
			var lv := 1.4 + (0.5 if cell % 2 == 0 else 0.0)
			if fposmod(u + v, 2.0) < 0.12 or fposmod(u - v, 2.0) < 0.12:
				lv -= 0.6
			if lam > 0.0:
				return rc(["br2", "br3", "y0", "y1", "y2"], 1.4 + 2.6 * lam, x, y)
			lv += (vnoise(p.x * 0.3, p.z * 0.3, 4) - 0.5) * 0.6
			if p.z > 26:
				return ["br1", 0.45]   # espelhado
			return rc(["br0", "br1", "br2", "br3"], lv, x, y)
		"wallside":
			# papel de parede vinho com listras e o lambri embaixo
			var lv := 1.6 + 1.6 * lam + 0.4 * clampf(p.z / SL_END, 0.0, 1.0)
			if p.y < 1.6:
				return rc(["br0", "br1", "br2", "br3"], 1.3 + (0.6 if fposmod(p.z, 1.6) < 0.1 else 0.0) + lam, x, y)
			if absf(p.y - 1.65) < 0.08 or absf(p.y - (BAL_Y - 0.3)) < 0.1:
				return rc(["br3", "y0", "y1"], 1.0 + lam, x, y)
			if fposmod(p.z, 0.8) < 0.1:
				lv -= 0.7
			if fposmod(p.z, 7.0) < 4.0 and p.y > 7.2 and p.y < 14.0:
				# os espelhos altos das galerias
				return rc(["d1", "st0", "st1", "st2", "st3"], 1.6 + lam + (0.8 if fposmod(p.y - p.z * 0.4, 3.0) < 0.5 else 0.0), x, y)
			return rc(["ink", "r0", "r1", "r2"], lv, x, y)
		"endwall":
			var lv := 1.0 + 0.6 * maxf(0.0, -n.z)
			if absf(p.y - 1.2) < 0.15 or absf(p.y - 13.8) < 0.2:
				return rc(["br3", "y0", "y1"], 1.2, x, y)
			return rc(["ink", "r0", "r1", "r2"], lv + (vnoise(p.x, p.y, 2) - 0.5) * 0.5, x, y)
		"ceiling":
			# forro em caixotões com filete dourado
			var a := fposmod(p.x, 3.2)
			var b := fposmod(p.z, 3.2)
			var lv := 1.4 + 0.8 * clampf(p.z / SL_END, 0.0, 1.0)
			if a < 0.3 or b < 0.3:
				return rc(["br1", "br2", "br3", "y0"], lv + 0.2, x, y)
			if a < 0.5 or b < 0.5:
				lv -= 0.6
			return rc(["ink", "p0", "p1", "p2"], lv * 0.8, x, y)
		"col":
			# coluna de mármore creme com veio
			var lv := 2.2 + 2.0 * lam + 1.2 * maxf(0.0, -n.z) - 0.6 * maxf(0.0, n.x * (1.0 if p.x > 0 else -1.0))
			if vnoise(p.y * 1.5 + p.z, n.x * 3.0, 6) > 0.72:
				lv -= 0.9
			if fposmod(p.y, 5.5) < 0.35:
				return rc(["br2", "br3", "y0", "y1"], 1.4 + lam * 2.0, x, y)
			return rc(["g1", "g2", "g3", "cream", "white"], lv, x, y)
		"bal":
			var lv := 1.4 + 1.6 * maxf(0.0, n.y) + 1.0 * maxf(0.0, -n.z) + 1.8 * lam
			if n.y < 0.5 and absf(n.x) > 0.5 and fposmod(p.z, 0.55) < 0.25 and p.y > BAL_Y + 0.15:
				return rc(["br1", "br2", "br3", "y0"], lv * 0.7, x, y)
			return rc(["g1", "g2", "g3", "cream", "white"], lv, x, y)
		"lustre":
			var lv := 2.0 + 1.6 * maxf(0.0, -n.z)
			if hsh(x, y, 3) > 0.7:
				return rc(["y0", "y1", "y2", "white"], 2.6, x, y)
			return rc(["br2", "br3", "y0", "y1", "y2"], lv, x, y)
		"chair":
			return rc(["br0", "br1", "br2", "y0"], 1.0 + 1.2 * maxf(0.0, n.y) + 1.6 * lam, x, y)
		"piano":
			return rc(["ink", "d1", "d2", "g0", "g2"], 1.0 + 1.5 * maxf(0.0, n.y) + 2.0 * lam, x, y)
	return "g1"

func scene_salao() -> Image:
	reset_scene()
	CAM = Vector3(0, 4.6, 0)
	YH = 146.0
	SUN = Vector3(-0.22, 0.30, 1.0).normalized()
	fog_start = 160.0
	fog_end = 500.0
	fog_max = 0.6
	mat = sl_mat
	# lá fora, pelos janelões: a serra no fim da tarde
	backdrop = sky_backdrop(["b2", "b3", "cream", "y1", "y2"], 0.4, 3.6, 3)
	clouds(backdrop, 9, 60, 110, 9, "y2", "y1", "r3")
	ridge(backdrop, 150, 50, 0.011, 71, ["p0", "p1", "b2"], 1.3, -1.0)
	ridge(backdrop, 172, 34, 0.02, 81, ["ink", "b0", "p0", "b1"], 1.6, -1.0)
	ridge(backdrop, 200, 26, 0.03, 91, ["ink", "gr0", "gr1"], 1.2, -1.0)
	# sol baixo atrás das janelas
	for yy in range(110, 150):
		for xx in range(250, 330):
			var dd := Vector2(xx - 288, yy - 132).length()
			if dd < 9:
				P(backdrop, xx, yy, "y2" if dd < 7 else "y1")
			elif dd < 24 and bayer(xx, yy) < (24 - dd) / 30.0:
				P(backdrop, xx, yy, "y2")
	box(Vector3(-SL_W, -1, -10), Vector3(SL_W, 0, SL_END), "floor", {"cast": false, "edge": false})
	box(Vector3(-40, -1, -10), Vector3(-SL_W, SL_H, SL_END), "wallside")
	box(Vector3(SL_W, -1, -10), Vector3(40, SL_H, SL_END), "wallside")
	box(Vector3(-40, SL_H, -10), Vector3(40, SL_H + 2, SL_END + 4), "ceiling", {"edge": false})
	box(Vector3(-40, -1, SL_END), Vector3(40, SL_H, SL_END + 1.2), "endwall", {"hole": sl_win_hole})
	# galerias (balcões) dos dois lados
	for s in [-1, 1]:
		var xi: float = s * (SL_W - 3.2)
		var a := Vector3(minf(xi, s * SL_W), BAL_Y - 0.5, -10)
		var b := Vector3(maxf(xi, s * SL_W), BAL_Y, SL_END)
		box(a, b, "bal")
		box(Vector3(xi - 0.15 if s > 0 else xi - 0.1, BAL_Y, -10), Vector3(xi + 0.1 if s < 0 else xi + 0.15, BAL_Y + 1.1, SL_END), "bal", {"cast": false})
		# colunas
		for k in 11:
			var z := 8.0 + k * 8.0
			cyl(s * (SL_W - 3.9), z, 0.7, 0, SL_H, "col")
	# lustres
	for z in [30.0, 52.0, 74.0]:
		ell(Vector3(0, 12.4, z), Vector3(2.6, 1.6, 2.6), "lustre", {"cast": false})
		ell(Vector3(0, 11.2, z), Vector3(1.4, 0.9, 1.4), "lustre", {"cast": false})
	# cadeiras douradas empilhadas e o piano de cauda fechado
	var rng := RandomNumberGenerator.new()
	rng.seed = 8
	for c in [[-11.5, 30], [-11.5, 33], [10.5, 40], [10.8, 43]]:
		for k in 4:
			box(Vector3(c[0], k * 0.55, c[1]), Vector3(c[0] + 1.0, k * 0.55 + 0.45, c[1] + 1.0), "chair")
	box(Vector3(5.5, 0.9, 60), Vector3(10.5, 1.9, 66), "piano")
	box(Vector3(6.0, 0, 61), Vector3(6.4, 0.9, 61.4), "piano")
	box(Vector3(9.6, 0, 61), Vector3(10.0, 0.9, 61.4), "piano")
	shafts = true
	shaft_k = 0.05
	shaft_max = SL_END
	var img := render()
	# torcida: em pé nas galerias (de traje passeio completo) e no salão, atrás do ringue
	var pp := []
	var sd := 700
	for s in [-1, 1]:
		var z := 16.0
		while z < SL_END - 4:
			sd += 1
			if hsh(sd, 1, 1) > 0.2:
				pp.append([s * (SL_W - 2.4), BAL_Y, z, "stand", sd, hsh(sd, 2, 2) > 0.8])
			z += 1.25
	for row in 3:
		var x := -11.0
		while x < 11.0:
			sd += 1
			if hsh(sd, row, 6) > 0.18:
				pp.append([x + hsh(sd, 7, 7) * 0.5, 0.0, 19.0 + row * 2.4 + hsh(sd, 8, 8), "stand", sd, hsh(sd, 9, 9) > 0.8])
			x += 1.1
	pp.sort_custom(func(a, b): return a[2] > b[2])
	for q in pp:
		person(img, q[0], q[1], q[2], q[3], q[4], q[5])
	# correntes dos lustres
	for z in [30.0, 52.0, 74.0]:
		var a := proj(Vector3(0, SL_H, z))
		var b := proj(Vector3(0, 14.0, z))
		if b.y > 47:
			L.line(img, int(a.x), maxi(46, int(a.y)), int(b.x), int(b.y), "br2")
	# placa de bronze sobre a porta do fundo: SALÃO NOBRE, e o aviso TRAJE PASSEIO COMPLETO
	var tp := proj(Vector3(0, 16.4, SL_END))
	L.R(img, int(tp.x) - 32, int(tp.y) - 1, 64, 11, "ink")
	L.R(img, int(tp.x) - 31, int(tp.y), 62, 9, "br2")
	L.R(img, int(tp.x) - 31, int(tp.y), 62, 1, "y0")
	L.text_center(img, "SALÃO NOBRE", int(tp.x), int(tp.y) + 1, "y2")
	var ban := proj(Vector3(-SL_W + 3.3, BAL_Y + 1.1, 40.0))
	var ban2 := proj(Vector3(SL_W - 3.3, BAL_Y + 1.1, 40.0))
	# faixa do torneio estendida entre as duas galerias
	var by := int(ban.y)
	L.R(img, int(ban.x), by, int(ban2.x - ban.x), 14, "ink")
	for yy in range(by + 1, by + 13):
		for xx in range(int(ban.x) + 1, int(ban2.x) - 1):
			P(img, xx, yy, rc(["cream", "white"], 0.5 + 0.4 * sin(xx * 0.2), xx, yy))
	L.text_center(img, "TORNEIO DO NÃO CONSTA", int((ban.x + ban2.x) / 2), by + 4, "r1")
	var st := {
		"canvas": ["g3", "cream", "white"], "canvas_lv": 0.9,
		"canvas_fn": func(x: int, y: int, c: String) -> String:
			var e := Vector2((x - 320) / 150.0, (y - 302) / 34.0).length()
			if absf(e - 1.0) < 0.022:
				return "y0"
			if absf(e - 0.94) < 0.014:
				return "y1"
			return c,
		"skirt": func(im: Image) -> void:
			for y in range(CANVAS_BOT + 1, SKIRT_BOT + 1):
				for x in range(XL_B, XR_B + 1):
					var c := rc(["r0", "r1", "r2"], 1.5 - (y - CANVAS_BOT) * 0.06 + (0.5 if (x / 6) % 2 == 0 else 0.0), x, y)
					if y == SKIRT_BOT - 1 or (y - CANVAS_BOT) == 3:
						c = "y0"
					P(im, x, y, c)
			L.R(im, XL_B, CANVAS_BOT + 1, XR_B - XL_B + 1, 1, "ink"),
		"rope": ["y1", "y0"], "twist": false,
		"post": func(im: Image, x: int, yb: int, h: int, tape: String) -> void:
			post_pipe(im, x, yb, h, tape, ["br1", "br3", "y0", "y2"]),
	}
	ring_back(img, st)
	regulamento(img, 18, 228, "bronze")
	lutadores(img)
	ring_front(img, st)
	banco(img, 556, 340)
	return img

# ============================================================== peças comuns de humor
## placa do regulamento num cavalete, com a ficha assinada pela pata
func regulamento(img: Image, x: int, y: int, estilo: String) -> void:
	var bg := "white"
	var fg := "d2"
	var fr := "br1"
	match estilo:
		"lousa":
			bg = "gr0"
			fg = "cream"
			fr = "br2"
		"bronze":
			bg = "cream"
			fg = "br0"
			fr = "y0"
	# pés do cavalete
	L.line(img, x + 12, y + 46, x + 5, y + 74, "ink")
	L.line(img, x + 13, y + 46, x + 6, y + 74, fr)
	L.line(img, x + 74, y + 46, x + 81, y + 74, "ink")
	L.line(img, x + 73, y + 46, x + 80, y + 74, fr)
	L.R(img, x, y, 88, 50, "ink")
	L.R(img, x + 1, y + 1, 86, 48, fr)
	L.R(img, x + 3, y + 3, 82, 44, bg)
	L.text_center(img, "REGULAMENTO", x + 44, y + 5, fg)
	L.R(img, x + 6, y + 13, 76, 1, fg)
	for k in 5:
		var w := 50 - (k * 7) % 18
		L.R(img, x + 6, y + 17 + k * 4, w, 1, "g2" if estilo != "lousa" else "gr2")
	# item novo colado: URSO PODE (fora da versão em camadas: o texto não está no fase10d1-textos.md)
	if not (CAMADAS and estilo == "lousa"):
		L.R(img, x + 4, y + 37, 57, 9, "ink")
		L.R(img, x + 5, y + 38, 55, 7, "y1")
		L.text(img, "URSO PODE", x + 6, y + 38, "d2")
	ficha(img, x + 60, y + 18)

## o banco do córner (de madeira, o que o urso quebra)
func banco(img: Image, x: int, yb: int) -> void:
	L.R(img, x - 17, yb - 20, 36, 7, "ink")
	L.R(img, x - 16, yb - 19, 34, 5, "br2")
	L.R(img, x - 16, yb - 19, 34, 1, "br3")
	L.R(img, x - 16, yb - 15, 34, 1, "br1")
	for lx in [x - 13, x + 11]:
		L.R(img, lx - 1, yb - 14, 5, 15, "ink")
		L.R(img, lx, yb - 14, 3, 14, "br1")
		L.R(img, lx, yb - 14, 1, 14, "br2")
	L.R(img, x - 12, yb - 7, 26, 2, "ink")
	L.R(img, x - 11, yb - 7, 24, 1, "br1")
	# toalha e garrafa
	L.R(img, x - 6, yb - 23, 12, 4, "ink")
	L.R(img, x - 5, yb - 22, 10, 3, "white")
	L.R(img, x + 18, yb - 12, 6, 12, "ink")
	L.R(img, x + 19, yb - 11, 4, 10, "b2")
	L.R(img, x + 19, yb - 11, 1, 10, "b3")

# ============================================================== prancha lado a lado
func lado_a_lado(outs: Dictionary) -> void:
	var W := 640 * 3 + 16 * 4
	var H := 360 + 96
	var im: Image = L.blank(W, H)
	im.fill(L.C.d1)
	L.text(im, "10D - ARENA SECRETA DO TORNEIO: 3 PROPOSTAS (1X, COM O DISCÍPULO E O URSO EM PÉ COMO RÉGUA)", 16, 10, "y1", 2)
	var cap := {
		"A": ["A - A CISTERNA SECA", "a cisterna de pedra que abastecia o templo secou: os degraus viraram arquibancada,", "a lama rachou, a bica ficou seca, o aqueduto ao fundo. placa: PROIBIDO MERGULHAR."],
		"B": ["B - O HANGAR DO DIRIGÍVEL", "hangar de arco gigante com um dirigível velho amarrado no mastro. sol entrando", "pelos buracos do telhado, porta do fundo aberta para o campo. torcida nos caixotes."],
		"C": ["C - O SALÃO NOBRE", "salão de baile de um grande hotel fechado na serra. lustres, colunas, galerias com", "espelhos, janelões no pôr do sol, parquet encerado. traje passeio completo."],
	}
	var i := 0
	for k in ["A", "B", "C"]:
		var x := 16 + i * (640 + 16)
		L.R(im, x - 1, 39, 642, 362, "ink")
		blit(im, outs[k], x, 40)
		L.text(im, cap[k][0], x, 40 + 360 + 8, "y1")
		L.text(im, cap[k][1], x, 40 + 360 + 20, "cream")
		L.text(im, cap[k][2], x, 40 + 360 + 30, "cream")
		i += 1
	im.save_png(MOCK + "fase10d_arena_propostas_lado_a_lado.png")
