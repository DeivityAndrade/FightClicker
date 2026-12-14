extends RefCounted
## Fase 10d1 (Artista de Personagens): BIBLIOTECA do URSO (opp_sec_urso, ARMANDO PARDO). O corpo, a luz, o pelo em mechas, as
## garras e as cabeças são os da AMOSTRA v2 aprovada pelo dono ("gostei"): tools/art/make_amostra_fase10d_urso_v2.gd. O que esta
## lib acrescenta para a folha completa:
##   - build(P): desenha uma pose dada como DADOS (dicionário: massas do tronco, 4 membros raiz/junta/ponta/pata, cabeça,
##     fita, garras, mechas à mão, efeitos). As poses ficam em tools/art/make_sprites_fase10d_urso.gd.
##   - "org" por parte: a textura do pelo (manchas, mechas, pontas) anda JUNTO com a parte quando a pose só desloca 1–3 px
##     (respiração, tranco), para o pelo não "ferver" entre quadros.
##   - cabeças novas no mesmo encaixe: OFEGA (desceu, exposto: boca aberta, língua para fora, pálpebra caída) e KO (olho
##     fechado); e as cabeças pequenas do urso do templo (HEAD_T_*), no tamanho das pessoas das salas.
## Desenho virado para a DIREITA (a folha espelha). Quadro 176x144, pivô (95,138) depois de espelhar.

const W := 176
const H := 144
const GY := 138
const LV := Vector2(0.55, -0.83)

var L
var R := ""

func _init(l) -> void:
	L = l

## Rampa única do pelo (escuro -> claro). O sombreado usa 1..5; o 0 (d1) só nas sombras de contato e no fundo da perna.
const FUR := ["d1", "br0", "br1", "br2", "br3", "y0"]
const TAPE := ["g0", "g1", "g2", "g3"]
const WOOD := ["d1", "d2", "br0", "br1", "br2"]   # tronco velho do templo (madeira cinza de tempo)
const LOG := 9

const FAR_HIND := 1
const FAR_FRONT := 2
const TORSO := 3
const NEAR_HIND := 4
const NEAR_FRONT := 5
const HEAD := 7
const CLAW := 8

# ================================================================================================ cabeças (à mão)
## Perfil para a DIREITA, 36 colunas, âncora no canto de cima à esquerda; nuca nas colunas 0–5 (some no pescoço).
## # pelo (volume) | u focinho claro (volume) | h luz br3 | H ponta clara y0 | d mecha br1 | D sombra br0 | K sombra d1
## i dentro da orelha | T/t brinco de identificação | e olho (ink) | v reflexo do olho (d2) | N/n nariz | q/Q brilho do nariz
## x boca/garganta | g gengiva | G céu da boca | r/R língua | k dente | W presa
const HEAD_GUARDA := [
	".........hhhh",
	"........#hiih#",
	"........#iKi##...hhHhhHhH",
	".......##DD##T####hhhHhhhH#",
	"......#######Tt#####hhhhhhh#",
	".....########################",
	"....#################hhhhhh###",
	"...####################DDD##uuu",
	"..#####################heeuhhhhh#",
	".#############h########hDhuuuuuuhh",
	"##############h##########uuuuuuuNQqN",
	"#########h###d##########uuuuuuuNNqNN",
	"#########h###D###h#####uuuuuuuuNNNnN",
	"########d########h#D#uuuuuuuuuuuNNN",
	"########D###h###d##Dxxxxxxxxxxxxxu",
	"#####h######h###D###Duuuuuuuuuu#",
	"#####h#####d##########uuuuuuu#",
	"####d######D###DDDDDDDDDDD#",
	"####D####h######h########",
	"#########h#####d#######",
	".#######d####h#D######",
	".#######D####h#######",
	"....#..#..#..#..#..#",
	"....#..#..#.D#..#",
]
const HEAD_URRO := [
	"",
	"",
	"......#hh........hhHhhHhH",
	"...##iiK##########hhhHhhhH#",
	"......##T###########hhhhhhh#",
	".....###Tt###################",
	"....#################hhhhhh###",
	"...####################DDDD#uuu",
	"..#####################heeuhDhhh#",
	".#############h########hhhuuuDuuhh",
	"##############h##########uuDuuuuNQqN",
	"#########h###d##########uuuuuuuNNqNN",
	"#########h###D###h#####uuuuuuuuNNNnN",
	"########d########h#DuuuuuuuuuuuuNNN",
	"############h#######xgkgkgkgkggWW",
	"############h######xxxxxxxxxxxgW",
	"######h####d#######xxxxxxxxxxxxW",
	"######h############xxxGGGGGGGGW",
	"#####d##D###h###d##xxrrRRRrrrxW",
	"#####h######h###D###rrrrrrrrrxu",
	"#####h#####d#######xkgkgkgkgkuu",
	"####d######D####h##uuuuuuuuuuu",
	"####D####h######h###uuuuuuuu",
	"#########h#####DDDDDDDDDD",
	".#######d####h#D######",
	".#######D####h#######",
	"....#..#..#..#..#..#",
]
const HEAD_ROSNA := [
	"",
	"",
	"......#hh........hhhhhhhh",
	"...##iiK##D#######hhhHhhhH#",
	"......##T###########hhhhhhh#",
	".....###Tt###################",
	"....#################hhhhhh###",
	"...####################DDDD#uuu",
	"..#####################heeuhhhhh#",
	".#############h########hDhuuDuuuhh",
	"##############h##########uuuuuuuNQqN",
	"#########h###d##########uuuuuuuNNqNN",
	"#########h###D###h#####uuuuuuuuNNNnN",
	"########d########h#D#uuuuuugkgWuNNN",
	"########D###h###d##DxxxxxxxxxxWxxu",
	"#####h######h###D###DuuuuuuuuuW#",
	"#####h#####d##########uuuuuuu#",
	"####d######D###DDDDDDDDDDD#",
	"####D####h######h########",
	"#########h#####d#######",
	".#######d####h#D######",
	".#######D####h#######",
	"....#..#..#..#..#..#",
	"....#..#..#.D#..#",
]
const HEAD_FIX := {"h": "br3", "H": "y0", "d": "br1", "D": "br0", "K": "d1", "i": "d2", "T": "y1", "t": "y0",
	"e": "ink", "v": "d2", "N": "ink", "n": "d1", "q": "g0", "Q": "g2", "x": "ink", "g": "r1", "G": "r0",
	"r": "r2", "R": "r3", "k": "cream", "W": "white"}

# ================================================================================================ estado do quadro
var lab := PackedInt32Array()
var mat := PackedStringArray()
var uu := PackedFloat32Array()     # posição ao longo do membro (0 raiz .. 1 pata)
var wl := PackedFloat32Array()     # peso do volume LOCAL
var fl := PackedVector2Array()     # sentido do pelo por pixel
var fixc := PackedStringArray()
var outc := PackedStringArray()
var fx_px := {}
var head_rect := Rect2i()
var og := PackedVector2Array()     # deslocamento da parte (a textura anda com ela)
var cur_org := Vector2.ZERO

func reset() -> void:
	lab.resize(W * H); lab.fill(0)
	mat.resize(W * H); mat.fill("")
	uu.resize(W * H); uu.fill(0.0)
	wl.resize(W * H); wl.fill(0.0)
	fl.resize(W * H); fl.fill(Vector2(0, 1))
	fixc.resize(W * H); fixc.fill("")
	outc.resize(W * H); outc.fill("")
	fx_px = {}
	og.resize(W * H); og.fill(Vector2.ZERO)

func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)

func inb(x: int, y: int) -> bool:
	return x >= 0 and y >= 0 and x < W and y < H

func put(x: int, y: int, id: int, m: String, u: float, w: float, f := Vector2(0, 1)) -> void:
	if not inb(x, y) or y > GY:
		return
	var i := y * W + x
	lab[i] = id
	mat[i] = m
	uu[i] = u
	wl[i] = w
	fl[i] = f
	fixc[i] = ""
	og[i] = cur_org

func idat(x: int, y: int) -> int:
	return lab[y * W + x] if inb(x, y) else 0

func hashf(x: int, y: int, s: int) -> float:
	var h := (x * 73856093) ^ (y * 19349663) ^ (s * 83492791)
	return float(absi(h) % 1000) / 1000.0

const BAY := [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]
func bayer(x: int, y: int) -> float:
	return (float(BAY[posmod(y, 4)][posmod(x, 4)]) + 0.5) / 16.0

func smooth(a: float, b: float, t: float) -> float:
	var k := clampf((t - a) / (b - a), 0.0, 1.0)
	return k * k * (3.0 - 2.0 * k)

## ruído suave (manchas grandes do pelo)
func vnoise(x: float, y: float, s: int) -> float:
	var ix := int(floor(x))
	var iy := int(floor(y))
	var fx := x - ix
	var fy := y - iy
	var a := hashf(ix, iy, s)
	var b := hashf(ix + 1, iy, s)
	var c := hashf(ix, iy + 1, s)
	var d := hashf(ix + 1, iy + 1, s)
	var ux := fx * fx * (3.0 - 2.0 * fx)
	var uy := fy * fy * (3.0 - 2.0 * fy)
	return lerpf(lerpf(a, b, ux), lerpf(c, d, ux), uy)

# ================================================================================================ formas
func ell(id: int, c: Vector2, r: Vector2, rot := 0.0, f := Vector2(0, 1), u := 0.0, w := 0.0, m := "fur") -> void:
	var ext := int(ceil(maxf(r.x, r.y))) + 1
	var fn := f.normalized()
	for y in range(int(c.y) - ext, int(c.y) + ext + 1):
		for x in range(int(c.x) - ext, int(c.x) + ext + 1):
			var q := (Vector2(x + 0.5, y + 0.5) - c).rotated(-deg_to_rad(rot))
			if (q.x / r.x) * (q.x / r.x) + (q.y / r.y) * (q.y / r.y) <= 1.0:
				put(x, y, id, m, u, w, fn)

func cap(id: int, a: Vector2, b: Vector2, ra: float, rb: float, u0 := 0.0, u1 := 0.0, f = null, m := "fur") -> void:
	var x0 := int(minf(a.x - ra, b.x - rb)) - 1
	var x1 := int(maxf(a.x + ra, b.x + rb)) + 1
	var y0 := int(minf(a.y - ra, b.y - rb)) - 1
	var y1 := int(maxf(a.y + ra, b.y + rb)) + 1
	var d := b - a
	var l2 := maxf(d.length_squared(), 0.001)
	var fn: Vector2 = d.normalized() if f == null else (f as Vector2).normalized()
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			var p := Vector2(x + 0.5, y + 0.5)
			var t := clampf((p - a).dot(d) / l2, 0.0, 1.0)
			if p.distance_to(a + d * t) <= lerpf(ra, rb, t):
				var u := lerpf(u0, u1, t)
				put(x, y, id, m, u, smooth(0.15, 0.5, u), fn)

## Membro: raiz, junta, ponta + pata. O pelo do membro corre da raiz para a pata.
func limb(id: int, a: Vector2, b: Vector2, c: Vector2, ra: float, rb: float, rc: float, paw_c: Vector2, paw_r: Vector2, paw_rot := 0.0) -> void:
	cap(id, a, b, ra, rb, 0.0, 0.5, (b - a).normalized() * 0.6 + V(0, 0.4))
	cap(id, b, c, rb * 0.98, rc, 0.5, 0.9, (c - b).normalized() * 0.6 + V(0, 0.4))
	ell(id, paw_c, paw_r, paw_rot, (paw_c - c).normalized() + V(0, 0.5), 1.0, 1.0)

func head(rows: Array, tl: Vector2i) -> void:
	var mw := 0
	for r in rows.size():
		var s: String = rows[r]
		mw = maxi(mw, s.length())
		for cidx in s.length():
			var ch := s[cidx]
			if ch == ".":
				continue
			var x := tl.x + cidx
			var y := tl.y + r
			var w := clampf((cidx - 3) / 6.0, 0.0, 1.0)
			var f := V(-0.45, 1.0).normalized() if r > 9 else V(-1.0, 0.25).normalized()
			if ch == "#":
				put(x, y, HEAD, "fur", 0.0, w, f)
			elif ch == "u":
				put(x, y, HEAD, "muz", 0.0, 1.0, V(1, 0.3).normalized())
			else:
				put(x, y, HEAD, "fix", 0.0, 1.0, f)
				fixc[y * W + x] = HEAD_FIX[ch]
	head_rect = Rect2i(tl.x, tl.y, mw, rows.size())

## Franja: pontas de pelo para fora nas bordas a favor do pelo; tufos de 2–3 px, agrupados.
func franja(seed: int, dens := 0.5) -> void:
	var add := []
	var used := {}
	for y in H:
		for x in W:
			var i := y * W + x
			var id := lab[i]
			if id == 0 or id == CLAW or not mat[i] in ["fur"]:
				continue
			var n := Vector2.ZERO
			for dy in [-1, 0, 1]:
				for dx in [-1, 0, 1]:
					if (dx != 0 or dy != 0) and idat(x + dx, y + dy) == 0:
						n += Vector2(dx, dy)
			if n.length() < 0.5:
				continue
			n = n.normalized()
			var f := fl[i]
			if n.dot(f) < 0.15:
				continue
			var hx := x - int(og[i].x)
			var hy := y - int(og[i].y)
			if hashf(hx, hy, seed) > dens:
				continue
			var key := Vector2i(hx / 3, hy / 3)
			if used.has(key):
				continue
			used[key] = true
			var dvec := (n * 0.35 + f * 0.65).normalized()
			var ln := 2 + (1 if hashf(hx, hy, seed + 7) > 0.5 else 0)
			for k in range(1, ln + 1):
				var q := Vector2(x + 0.5, y + 0.5) + dvec * float(k)
				add.append([int(floor(q.x)), int(floor(q.y)), id, mat[i], uu[i], wl[i], f, og[i]])
				if k == 1:
					# tufo com base de 2 px
					var q2 := q + Vector2(-dvec.y, dvec.x) * (1.0 if hashf(hx, hy, seed + 3) > 0.5 else -1.0)
					add.append([int(floor(q2.x)), int(floor(q2.y)), id, mat[i], uu[i], wl[i], f, og[i]])
	for a in add:
		if inb(a[0], a[1]) and a[1] < GY and lab[a[1] * W + a[0]] == 0:
			cur_org = a[7]
			put(a[0], a[1], a[2], a[3], a[4], a[5], a[6])
	cur_org = Vector2.ZERO

# ================================================================================================ volume
func dist_field(mask: PackedByteArray) -> PackedFloat32Array:
	var d := PackedFloat32Array()
	d.resize(W * H)
	for i in W * H:
		d[i] = 0.0 if mask[i] == 0 else 999.0
	for y in H:
		for x in W:
			var i := y * W + x
			if d[i] == 0.0:
				continue
			var m := d[i]
			m = minf(m, d[i - 1] + 1.0) if x > 0 else 1.0
			m = minf(m, d[i - W] + 1.0) if y > 0 else 1.0
			if x > 0 and y > 0:
				m = minf(m, d[i - W - 1] + 1.414)
			if x < W - 1 and y > 0:
				m = minf(m, d[i - W + 1] + 1.414)
			d[i] = m
	for y in range(H - 1, -1, -1):
		for x in range(W - 1, -1, -1):
			var i := y * W + x
			if d[i] == 0.0:
				continue
			var m := d[i]
			m = minf(m, d[i + 1] + 1.0) if x < W - 1 else 1.0
			m = minf(m, d[i + W] + 1.0) if y < H - 1 else 1.0
			if x < W - 1 and y < H - 1:
				m = minf(m, d[i + W + 1] + 1.414)
			if x > 0 and y < H - 1:
				m = minf(m, d[i + W - 1] + 1.414)
			d[i] = m
	return d

func mask_of(ids: Array) -> PackedByteArray:
	var m := PackedByteArray()
	m.resize(W * H)
	for i in W * H:
		m[i] = 1 if lab[i] in ids else 0
	return m

func light_at(d: PackedFloat32Array, x: int, y: int, rr: float) -> Vector2:
	var dc := func(xx: int, yy: int) -> float:
		if not inb(xx, yy):
			return 0.0
		return minf(d[yy * W + xx], rr + 1.0)
	var g := Vector2(dc.call(x + 1, y) - dc.call(x - 1, y), dc.call(x, y + 1) - dc.call(x, y - 1))
	g += 0.5 * Vector2(dc.call(x + 1, y + 1) - dc.call(x - 1, y - 1), dc.call(x + 1, y + 1) - dc.call(x - 1, y - 1))
	g += 0.5 * Vector2(dc.call(x + 1, y - 1) - dc.call(x - 1, y + 1), -(dc.call(x + 1, y - 1) - dc.call(x - 1, y + 1)))
	var lam := 0.0
	if g.length() > 0.01:
		lam = (-g.normalized()).dot(LV)
	var e := clampf(1.0 - (d[y * W + x] - 1.0) / rr, 0.0, 1.0)
	e = e * (0.4 + 0.6 * e)
	return Vector2(lam, e)

var val := PackedFloat32Array()    # valor de luz por pixel (0..1), guardado para as mechas

func tone_of(v: float) -> int:
	if v < 0.2:
		return 1
	if v < 0.42:
		return 2
	if v < 0.65:
		return 3
	if v < 0.93:
		return 4
	return 5

func shade(seed: int) -> void:
	val.resize(W * H)
	val.fill(0.0)
	var body := [TORSO, NEAR_HIND, NEAR_FRONT, HEAD]
	var dg := dist_field(mask_of(body))
	var dall := dist_field(mask_of([FAR_HIND, FAR_FRONT, TORSO, NEAR_HIND, NEAR_FRONT, HEAD]))
	var dl := {}
	for id in [FAR_HIND, FAR_FRONT, NEAR_HIND, NEAR_FRONT, HEAD]:
		dl[id] = dist_field(mask_of([id]))
	var cen := {}
	var ext := {}
	var acc := {}
	for y in H:
		for x in W:
			var id0 := lab[y * W + x]
			if id0 == 0:
				continue
			if not acc.has(id0):
				acc[id0] = [Vector2.ZERO, 0, 9999, -1, 9999, -1]
			var a: Array = acc[id0]
			a[0] += Vector2(x, y); a[1] += 1
			a[2] = mini(a[2], x); a[3] = maxi(a[3], x); a[4] = mini(a[4], y); a[5] = maxi(a[5], y)
	for id0 in acc:
		var a: Array = acc[id0]
		cen[id0] = a[0] / float(a[1])
		ext[id0] = maxf(6.0, 0.5 * maxf(float(a[3] - a[2]), float(a[5] - a[4])))
	for y in H:
		for x in W:
			var i := y * W + x
			var id := lab[i]
			if id == 0 or id == CLAW or mat[i] == "fix":
				continue
			var lg := light_at(dg, x, y, 16.0)
			var v := 0.0
			var bias := 0.0
			if id == FAR_HIND or id == FAR_FRONT:
				var ll := light_at(dl[id], x, y, 6.0)
				v = ll.x * ll.y
				bias = -0.2
			elif id == TORSO or not dl.has(id):
				v = lg.x * lg.y
			else:
				var ll2 := light_at(dl[id], x, y, 6.0 if id != HEAD else 9.0)
				v = lerpf(lg.x * lg.y, ll2.x * ll2.y, wl[i])
			v *= 0.5
			v += 0.24 * clampf((Vector2(x, y) - cen[id]).dot(LV) / ext[id], -1.0, 1.0)
			# luz forte no alto do lombo: perto da borda de cima da silhueta
			if id in [TORSO, HEAD, NEAR_FRONT, NEAR_HIND] and uu[i] < 0.4:
				var up := 0
				for k in range(1, 6):
					if idat(x, y - k) == 0:
						up = k
						break
				if up > 0:
					v += 0.2 * float(6 - up) / 5.0
			# perna escurece descendo o osso
			if mat[i] == "fur" and id in [NEAR_FRONT, NEAR_HIND, FAR_FRONT, FAR_HIND]:
				v -= 0.26 * smooth(0.3, 0.85, uu[i])
			# barriga e parte de baixo: mais escura (oclusão)
			v -= 0.1 * clampf(1.0 - dall[i] / 4.0, 0.0, 1.0) * clampf(-(LV.dot(Vector2(0, 1))), 0.0, 1.0) * 0.0
			# manchas grandes de variação do marrom
			v += 0.12 * (vnoise((x - og[i].x) / 9.0, (y - og[i].y) / 7.0, seed) - 0.5)
			if mat[i] == "muz":
				bias += 0.32
			var vv := 0.4 + v + bias + (bayer(x - int(og[i].x), y - int(og[i].y)) - 0.5) * 0.06
			val[i] = vv
			if mat[i] == "tape":
				outc[i] = TAPE[clampi(int(vv * 4.0), 0, 3)]
			elif mat[i] == "wood":
				outc[i] = WOOD[clampi(int((vv + 0.1) * 5.0), 0, 4)]
			else:
				outc[i] = FUR[tone_of(vv)]

func darken(i: int, n := 1) -> void:
	var c := outc[i]
	var k := FUR.find(c)
	if k >= 0:
		outc[i] = FUR[clampi(k - n, 0, FUR.size() - 1)]
		return
	k = TAPE.find(c)
	if k >= 0:
		outc[i] = TAPE[clampi(k - n, 0, TAPE.size() - 1)]

func lighten(i: int, n := 1, cap_idx := 4) -> void:
	var k := FUR.find(outc[i])
	if k >= 0:
		outc[i] = FUR[clampi(k + n, 0, maxi(cap_idx, k))]

func ok_fur(i: int) -> bool:
	return lab[i] != 0 and lab[i] != CLAW and mat[i] in ["fur", "muz"]

## Sombra de contato: o que está atrás escurece encostado no que está na frente.
func contatos() -> void:
	var dk := []
	for y in H:
		for x in W:
			var i := y * W + x
			var id := lab[i]
			if id == 0 or id == CLAW or mat[i] == "fix":
				continue
			for o: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var j := idat(x + o.x, y + o.y)
				if j == 0 or j == id or j == CLAW:
					continue
				var jj: int = (y + o.y) * W + (x + o.x)
				var behind := false
				if id in [FAR_HIND, FAR_FRONT] and not j in [FAR_HIND, FAR_FRONT]:
					behind = true
				elif id == TORSO and j in [NEAR_HIND, NEAR_FRONT] and uu[jj] > 0.28:
					behind = true
				elif id == TORSO and j == HEAD and o.y < 0:
					behind = true
				elif id == HEAD and j == NEAR_FRONT and uu[jj] > 0.2:
					behind = true
				if behind:
					dk.append(i)
					break
	for i in dk:
		darken(i)

## MECHAS em escama: vão escuro em V entre as pontas e luz no alto de cada mecha, no sentido do pelo de cada pixel.
func mechas(seed: int) -> void:
	var dbg := dist_field(mask_of([FAR_HIND, FAR_FRONT, TORSO, NEAR_HIND, NEAR_FRONT, HEAD]))
	var dk := []
	var lt := []
	for y in H:
		for x in W:
			var i := y * W + x
			if not ok_fur(i) or mat[i] == "muz" or dbg[i] < 1.5:
				continue
			var f := fl[i]
			var n := Vector2(-f.y, f.x)
			var big := lab[i] in [TORSO, HEAD]
			var LEN := 6.0 if big else 4.0
			var WID := 4.0 if big else 3.0
			var p := Vector2(x + 0.5, y + 0.5) - og[i]
			var a := p.dot(f) + 1.3 * (vnoise(p.x / 6.0, p.y / 6.0, seed + 1) - 0.5) * LEN
			var row := floorf(a / LEN)
			var off := (WID * 0.5) if int(row) % 2 != 0 else 0.0
			var b := p.dot(n) + off
			var col := floorf(b / WID)
			var ca := a - row * LEN
			var cb := b - col * WID
			var t := absf(cb - WID * 0.5) / (WID * 0.5)   # 0 no meio da mecha, 1 na borda
			var cell := hashf(int(row), int(col), seed)
			if cell < 0.18:
				continue
			var v := val[i]
			if ca > LEN - 0.6 - t * (LEN * 0.55) and v > 0.18:
				dk.append(i)
			elif ca < 1.6 and t < 0.6 and v > 0.3 and cell > 0.45:
				lt.append(i)
	for i in dk:
		darken(i)
	for i in lt:
		lighten(i, 1, 5 if val[i] > 0.85 else 4)

## Mechas desenhadas à mão (dados da pose): cada traço é [tipo, pontos]. "crista" = luz forte com sombra embaixo;
## "dobra" = vinco escuro com luz em cima; "mecha" = mecha clara fina; "sombra" = só escurece.
func tracos(lista: Array) -> void:
	for t in lista:
		var tipo: String = t[0]
		var pts: Array = t[1]
		for s in range(pts.size() - 1):
			var a: Vector2 = pts[s]
			var b: Vector2 = pts[s + 1]
			var n := int(ceil(a.distance_to(b)))
			for k in n + 1:
				var q := a.lerp(b, float(k) / float(maxi(n, 1)))
				var x := int(floor(q.x))
				var y := int(floor(q.y))
				if not inb(x, y):
					continue
				var i := y * W + x
				if not ok_fur(i):
					continue
				match tipo:
					"crista":
						lighten(i, 1, 5)
						if inb(x, y + 1) and ok_fur(i + W):
							darken(i + W)
					"dobra":
						darken(i, 1)
						if inb(x, y - 1) and ok_fur(i - W):
							lighten(i - W, 1, 4)
					"mecha":
						lighten(i, 1, 4)
					"sombra":
						darken(i, 1)

## Pontas claras no alto do lombo (pardo grisalho): a franja e a borda de cima pegam a cor mais clara.
func pontas(seed: int) -> void:
	for y in range(1, H):
		for x in W:
			var i := y * W + x
			if not ok_fur(i) or lab[i] in [FAR_HIND, FAR_FRONT]:
				continue
			if idat(x, y - 1) != 0:
				continue
			if val[i] > 0.62 and hashf(x - int(og[i].x), y - int(og[i].y), seed) < 0.6:
				outc[i] = "y0" if val[i] > 0.78 else "br3"

## Fita velha no punho (só a pata da frente de perto), com a ponta esfiapada pendurada.
func fita(id: int, u0: float, u1: float, ponta: Vector2) -> void:
	for i in W * H:
		if lab[i] == id and mat[i] == "fur" and uu[i] >= u0 and uu[i] <= u1:
			mat[i] = "tape"
	for k in 4:
		var x := int(ponta.x) + (1 if k == 3 else 0)
		var y := int(ponta.y) + k
		if inb(x, y) and lab[y * W + x] == 0:
			put(x, y, id, "fix", 1.0, 1.0)
			fixc[y * W + x] = ["g2", "g2", "g1", "g3"][k]

## Garras longas e claras: n garras saindo da pata no sentido dir, em leque, curvando (curl graus até a ponta).
func garras(c: Vector2, rpaw: float, dir: Vector2, n: int, spread: float, ln: float, curl := 30.0) -> void:
	for k in n:
		var a := 0.0 if n == 1 else lerpf(-spread * 0.5, spread * 0.5, float(k) / float(n - 1))
		var d := dir.normalized().rotated(deg_to_rad(a))
		var p := c + d * (rpaw - 1.0)
		var steps := int(ceil(ln))
		for s in range(steps + 1):
			var t := float(s) / float(maxi(steps, 1))
			var dd := d.rotated(deg_to_rad(curl * t))
			var q := p + dd * float(s)
			var x := int(floor(q.x))
			var y := int(floor(q.y))
			if not inb(x, y) or y > GY:
				continue
			var col := "g1"
			if t > 0.2:
				col = "g3"
			if t > 0.5:
				col = "cream"
			if t > 0.8:
				col = "white"
			put(x, y, CLAW, "fix", 1.0, 1.0)
			fixc[y * W + x] = col

## Garras no chão: saem da frente da pata e encostam no chão.
func garras_chao(front_x: float, n: int, ln := 4) -> void:
	for k in n:
		var x0 := int(front_x) - k * 2
		var y0 := GY - 2 + (k % 2)
		for s in ln:
			var x := x0 + s
			var y := mini(y0 + (1 if s >= ln - 2 else 0), GY)
			var col: String = ["g1", "g3", "cream", "white", "white"][mini(s, 4)]
			if inb(x, y) and (lab[y * W + x] == 0 or s <= 1):
				put(x, y, CLAW, "fix", 1.0, 1.0)
				fixc[y * W + x] = col

# ================================================================================================ efeitos (sem contorno)
func fxp(x: int, y: int, c: String) -> void:
	if inb(x, y) and lab[y * W + x] == 0:
		fx_px[Vector2i(x, y)] = c

## Rastro grosso da patada: faixa que engrossa até a pata (miolo branco, borda creme e azul), mais 3 linhas de velocidade.
func rastro(c: Vector2, r: float, a0: float, a1: float, larg := 6.0) -> void:
	var steps := int(absf(a1 - a0) * (r + larg) / 30.0)
	for s in steps + 1:
		var t := float(s) / float(steps)
		var a := deg_to_rad(lerpf(a0, a1, t))
		var w := larg * smooth(0.0, 0.85, t)
		var dir := Vector2(cos(a), sin(a))
		var k := 0.0
		while k <= w:
			var rr := r + k
			var p := c + dir * rr
			var rel := k / maxf(w, 0.01)
			var col := "white"
			if rel > 0.45:
				col = "cream"
			if rel > 0.8:
				col = "b3"
			if t < 0.35 and col == "white":
				col = "cream"
			fxp(int(floor(p.x)), int(floor(p.y)), col)
			k += 0.5
	# linhas de velocidade por fora do arco
	for j in 3:
		var aj := deg_to_rad(lerpf(a0, a1, 0.35 + 0.2 * float(j)))
		var dj := Vector2(cos(aj), sin(aj))
		var tg := Vector2(dj.y, -dj.x)
		var base := c + dj * (r + larg + 3.0)
		for s in range(0, 7 - j * 2):
			fxp(int(floor(base.x + tg.x * s)), int(floor(base.y + tg.y * s)), "b3")

## Rastros das garras do arranhão: arcos finos paralelos que terminam nas pontas das garras.
func rastro_garras(c: Vector2, r: float, a0: float, a1: float, n: int) -> void:
	for j in n:
		var rr := r + float(j) * 3.0
		var steps := int(absf(a1 - a0) * rr / 25.0)
		for s in steps + 1:
			var t := float(s) / float(steps)
			if t < 0.15 * float(j % 2):
				continue
			var a := deg_to_rad(lerpf(a0, a1, t))
			var p := c + Vector2(cos(a), sin(a)) * rr
			var col := "white" if t > 0.6 else ("y2" if t > 0.3 else "cream")
			fxp(int(floor(p.x)), int(floor(p.y)), col)

func velocidade(pts: Array) -> void:
	for pt in pts:
		var p: Vector2 = pt[0]
		var ln: int = pt[1]
		for s in ln:
			fxp(int(p.x) - s, int(p.y), "b2" if s > ln / 2 else "b3")

func poeira(c: Vector2, n: int, seed: int) -> void:
	for k in n:
		var o := Vector2(hashf(k, seed, 1) * 2.0 - 1.0, -hashf(k, seed, 2)) * Vector2(9, 5)
		var r := 1.0 + hashf(k, seed, 3) * 1.6
		for y in range(int(c.y + o.y - r) - 1, int(c.y + o.y + r) + 2):
			for x in range(int(c.x + o.x - r) - 1, int(c.x + o.x + r) + 2):
				var d := Vector2(x + 0.5, y + 0.5).distance_to(c + o)
				if d <= r and y <= GY:
					fxp(x, y, "g3" if d < r * 0.5 else "g2")

# ================================================================================================ poses (desenho para a DIREITA)
## Comprimentos fixos: pata de trás coxa 22 / canela 15; pata da frente braço 20 / antebraço 14.
func acabamento(seed: int, lista: Array) -> void:
	shade(seed)
	contatos()
	mechas(seed * 13)
	tracos(lista)
	pontas(seed * 7)

func render() -> Image:
	var im := Image.create_empty(W, H, false, Image.FORMAT_RGBA8)
	for y in H:
		for x in W:
			var i := y * W + x
			if lab[i] == 0:
				continue
			var c := fixc[i] if mat[i] == "fix" else outc[i]
			if c == "":
				c = "br1"
			im.set_pixel(x, y, L.col(c))
	for y in H:
		for x in W:
			if lab[y * W + x] != 0:
				continue
			for o: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				if idat(x + o.x, y + o.y) != 0:
					im.set_pixel(x, y, L.col("ink"))
					break
	for k in fx_px:
		var p: Vector2i = k
		if im.get_pixel(p.x, p.y).a == 0.0:
			im.set_pixel(p.x, p.y, L.col(fx_px[k]))
	return im

# ================================================================================================ prancha
func flipped(im: Image) -> Image:
	var c: Image = im.duplicate()
	c.flip_x()
	return c

func scaled(im: Image, k: int) -> Image:
	var b: Image = im.duplicate()
	b.resize(im.get_width() * k, im.get_height() * k, Image.INTERPOLATE_NEAREST)
	return b

func bbox(im: Image) -> Rect2i:
	var x0 := 9999
	var y0 := 9999
	var x1 := -1
	var y1 := -1
	for y in im.get_height():
		for x in im.get_width():
			if im.get_pixel(x, y).a > 0.0:
				x0 = mini(x0, x); y0 = mini(y0, y); x1 = maxi(x1, x); y1 = maxi(y1, y)
	return Rect2i(x0, y0, x1 - x0 + 1, y1 - y0 + 1)

func bbox_corpo() -> Rect2i:
	var x0 := 9999
	var y0 := 9999
	var x1 := -1
	var y1 := -1
	for y in H:
		for x in W:
			if lab[y * W + x] != 0:
				x0 = mini(x0, x); y0 = mini(y0, y); x1 = maxi(x1, x); y1 = maxi(y1, y)
	return Rect2i(x0 - 1, y0 - 1, x1 - x0 + 3, y1 - y0 + 3)


# ================================================================================================ cabeças novas (10d1)
## OFEGA: a cabeça da guarda com a pálpebra caída e a boca aberta, a língua para fora (desceu da patada: exposto, cansado).
func head_ofega() -> Array:
	var r: Array = HEAD_GUARDA.duplicate()
	r[8] = "..#####################hDeuhhhhh#"
	r[15] = "#####h######h###D###Dxxxrrrrrrrr"
	r[16] = "#####h#####d##########uuuuuuurRr"
	r[17] = "####d######D###DDDDDDDDDDD#...r"
	r[15] = r[15].substr(0, 26) + "R" + r[15].substr(27)
	r[17] = r[17].rpad(29, ".").substr(0, 29) + "rRr"
	r[18] = r[18].rpad(29, ".").substr(0, 29) + "rrR"
	r[19] = r[19].rpad(30, ".").substr(0, 30) + "G"
	return r

## KO: olho fechado (risco) e a língua para fora.
func head_ko() -> Array:
	var r := head_ofega()
	r[8] = "..#####################hDDuhhhhh#"
	r[9] = ".#############h########hhhuuuuuuhh"
	return r

const HEAD_T_GUARDA := [
	".....#hh#",
	"....#hiih#..hHhhH",
	".....#iK###hhhhhhh#",
	"....#####T####hhhhhh",
	"...######t######DDD##",
	"..##############hee#hhh",
	".################D#uuuuNQ",
	"##########h#######uuuuuNqNN",
	"##########d######uuuuuuNNnN",
	"######h##D######uuuuuuuu##",
	"######d####h##Dxxxxxxxxxu",
	"#####D#####d####uuuuu#",
	"####h#####DDDDDDDD#",
	"####d############",
	".#..#..#..#..#",
	"....#..#..#..#",
]
const HEAD_T_URRO := [
	"",
	"..#hhh##....hHhhH",
	".#iiK######hhhhhhh#",
	"....##T#######hhhhhh",
	"...###t#########DDDD#",
	"..##############Dee#hhh",
	".################D#uuDuNQ",
	"##########h#######uuuDuNqNN",
	"##########d######uuuuuuNNnN",
	"######h##D######uuuuuuuu##",
	"###############xgkgkgkWWu",
	"###############xxxxxxxxW",
	"###############xxrrRrrxx",
	"######d####h###xkgkgkW#",
	"#####D#####d##uuuuuuuuu",
	"####h#####D#####uuuuuu",
	"####d#####DDDDDDDD",
	".#..#..#..#..#",
	"....#..#..#..#",
]

## PISCA: a guarda de olho fechado, boca fechada (sentado nos destroços).
func head_pisca() -> Array:
	var r: Array = HEAD_GUARDA.duplicate()
	r[8] = "..#####################hDDuhhhhh#"
	r[9] = ".#############h########hhhuuuuuuhh"
	return r

## Espelha as linhas da cabeça (o urso do templo vira a cabeça para o outro lado).
func espelho(rows: Array) -> Array:
	var w := 0
	for r in rows:
		w = maxi(w, (r as String).length())
	var o := []
	for r in rows:
		var t: String = (r as String).rpad(w, ".")
		var rv := ""
		for k in range(w - 1, -1, -1):
			rv += t[k]
		o.append(rv)
	return o

func head_rows(nome: String) -> Array:
	if nome.ends_with("_esp"):
		return espelho(head_rows(nome.trim_suffix("_esp")))
	match nome:
		"pisca": return head_pisca()
		"guarda": return HEAD_GUARDA
		"rosna": return HEAD_ROSNA
		"urro": return HEAD_URRO
		"ofega": return head_ofega()
		"ko": return head_ko()
		"t_guarda": return HEAD_T_GUARDA
		"t_urro": return HEAD_T_URRO
	return HEAD_GUARDA

# ================================================================================================ pose como DADOS
## P: {far_hind, far_front, near_hind, near_front: [a, b, c, ra, rb, rc, paw_c, paw_r, paw_rot]; torso: [[c, r, rot, flow]];
## neck: [a, b, ra, rb, flow]; tail: c; thigh: [[c, r, rot, flow]] (coxa de perto, antes da perna); head: [nome, Vector2i];
## head_front: true = cabeça na frente da pata da frente; fita: [u0, u1, ponta]; franja: [seed, dens]; tracos; garras;
## chao: [[x, n, ln]]; fx: [[tipo, args...]]; seed; org: {parte: Vector2} (deslocamento para a textura);
## extra: [[id, c, r, rot, flow, mat]] (objetos simples, ex. o tronco do templo, desenhados por último)}
var paws := {}      # id -> centro da pata (desenho para a direita), para hands/head_at

func _limb_from(id: int, d: Array) -> void:
	limb(id, d[0], d[1], d[2], d[3], d[4], d[5], d[6], d[7], d[8] if d.size() > 8 else 0.0)
	paws[id] = d[6]

func build(P: Dictionary) -> void:
	reset()
	paws = {}
	var org: Dictionary = P.get("org", {})
	var seed: int = P.get("seed", 1)
	cur_org = org.get("far", Vector2.ZERO)
	if P.has("far_hind"):
		_limb_from(FAR_HIND, P.far_hind)
	if P.has("far_front") and not P.get("far_front_over", false):
		_limb_from(FAR_FRONT, P.far_front)
	cur_org = org.get("torso", Vector2.ZERO)
	for t in P.get("torso", []):
		ell(TORSO, t[0], t[1], t[2], t[3])
	if P.has("neck"):
		var n: Array = P.neck
		cap(TORSO, n[0], n[1], n[2], n[3], 0, 0, n[4])
	if P.has("tail"):
		ell(TORSO, P.tail, V(2.5, 2.2), 0, V(-0.6, 0.8))
	cur_org = org.get("near_hind", org.get("torso", Vector2.ZERO))
	for t in P.get("thigh", []):
		ell(NEAR_HIND, t[0], t[1], t[2], t[3], 0.2, 0.3)
	if P.has("near_hind"):
		_limb_from(NEAR_HIND, P.near_hind)
	var hf: bool = P.get("head_front", false)
	cur_org = org.get("head", Vector2.ZERO)
	if not hf and P.has("head"):
		head(head_rows(P.head[0]), P.head[1])
	cur_org = Vector2.ZERO
	for e in P.get("extra", []):
		ell(e[0], e[1], e[2], e[3], e[4], 0.0, 1.0, e[5])
	cur_org = org.get("near_front", Vector2.ZERO)
	if P.has("near_front"):
		_limb_from(NEAR_FRONT, P.near_front)
	if P.get("far_front_over", false):
		cur_org = org.get("far", Vector2.ZERO)
		_limb_from(FAR_FRONT, P.far_front)
	cur_org = org.get("head", Vector2.ZERO)
	if hf and P.has("head"):
		head(head_rows(P.head[0]), P.head[1])
	cur_org = Vector2.ZERO
	for e in P.get("marks", []):
		pass
	if P.has("fita"):
		var f: Array = P.fita
		fita(NEAR_FRONT, f[0], f[1], f[2])
	var fr: Array = P.get("franja", [seed, 0.5])
	franja(fr[0], fr[1])
	acabamento(seed, P.get("tracos", []))
	for g in P.get("garras", []):
		garras(g[0], g[1], g[2], g[3], g[4], g[5], g[6])
	for c in P.get("chao", []):
		garras_chao(c[0], c[1], c[2])
	for e in P.get("fx", []):
		match str(e[0]):
			"rastro": rastro(e[1], e[2], e[3], e[4])
			"garras": rastro_garras(e[1], e[2], e[3], e[4], e[5])
			"vel": velocidade(e[1])
			"poeira": poeira(e[1], e[2], e[3])
