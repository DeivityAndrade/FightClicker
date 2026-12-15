extends RefCounted
## Fase 10e2 (Artista de Personagens): BIBLIOTECA do DONO DO TORNEIO (o caçador de recompensas que é o demônio).
## Mesmo motor do urso v2 e da PRENSA (tools/art/ciborgue10d2_lib.gd): corpo por massas (elipses, cápsulas, polígonos) num
## mapa de partes, braços e pernas por IK de 2 ossos com comprimento FIXO por forma, volume pela luz única (cima e frente)
## com campo de distância de cada parte e do corpo inteiro, rampas de material, contorno 1 px só na silhueta, sombra de
## contato entre partes, cabeças à mão como dados. Só as 45 cores da paleta (pixel_lib.gd), sem modulate.
##
## Identidade 100% nossa. Referência do dono = SÓ CLIMA (pôr do sol, poeira dourada, couro e metal escuro, brasa).
## NÃO vem dela: braço com espinhos de um lado só, pistola clara de cabo trabalhado, recorte do chapéu e da gola alta,
## rosto e barba, ombreira em placas. NADA do John: sem tiro, bala, cartucho, cinto de balas, mira, sem o gesto
## "fecho e dois toques". NADA do Visitante: sem esticar, sem verde, sem feixe de cima (a alma vai na HORIZONTAL).
##
## Propostas (st):
##  A. O SOBRETUDO  - caçador alto e magro, chapéu de aba larga e RETA (copa baixa), sobretudo de poeira até a canela,
##     colete escuro, coldre vazio no quadril de cá, relicário de latão na fivela, espora. Demônio: a aba vira o par de
##     chifres largos para trás, o sobretudo vira couro DELE (abas rasgadas pendendo dos ombros como asas fechadas), as
##     costuras viram rachaduras de brasa, a mão de cá vira brasa. Cinto, coldre, relicário e espora continuam (mesma pessoa).
##  B. O PELEGO    - caçador de peles parrudo, casaco de pele de bisão com gola de pelo, gorro de pele. Demônio: o pelo
##     vira juba, chifres de touro para os lados, corcova. (Lembra o urso: pelo e massa.)
##  C. O CARVOEIRO - caçador seco de colete e manga arregaçada, chapéu-coco. Demônio: corpo de carvão rachado com brasa
##     por dentro, chifres curtos. (Lembra a PRENSA: metal/rocha escura e brilho nas juntas; "monstro de lava" genérico.)
##
## Quadro 176x152, desenhado virado para a DIREITA (a folha espelha; no jogo ele olha para a ESQUERDA). Chão GY = 146.

const W := 176
const H := 152
const GY := 146
const LV := Vector2(0.55, -0.83)

var L
var COXA := 25.0
var CANELA := 25.0
var BR := 20.0
var AB := 19.0

func _init(l) -> void:
	L = l

const RAMP := {
	"skin": ["br0", "sk0", "sk1", "sk2"],
	"felt": ["ink", "d1", "d2", "g0"],
	"coat": ["ink", "br0", "br1", "br2", "br3"],
	"vest": ["ink", "d1", "d2", "g0"],
	"shirt": ["g1", "g2", "g3", "cream"],
	"pants": ["ink", "d1", "st0", "st1"],
	"boot": ["ink", "br0", "br1", "br2"],
	"leather": ["ink", "br0", "br1", "br2"],
	"gold": ["br1", "br2", "br3", "y0", "y1"],
	"hide": ["ink", "d1", "d2", "r0", "r1"],
	"wing": ["ink", "d1", "d2", "r0", "r1"],
	"lenco": ["ink", "b0", "b1", "b2"],
	"horn": ["ink", "d1", "d2", "g0", "g1"],
	"ember": ["r0", "r1", "r2", "r3", "y0"],
	"hair": ["d1", "d2", "g0", "g1", "g2"],
	"fur": ["br0", "br1", "br2", "br3", "cream"],
	"coal": ["ink", "d1", "d2", "g0"],
	"gun": ["ink", "d1", "st0", "st1"],
	"spur": ["d1", "st1", "st2", "st3"],
}
const BIAS := {"skin": 0.1, "shirt": 0.05, "ember": 0.15, "hide": -0.1, "wing": -0.14}
const EMISSIVO := ["ember"]

# ================================================================================================ estado do quadro
var lab := PackedInt32Array()
var mat := PackedStringArray()
var fixc := PackedStringArray()
var outc := PackedStringArray()
var fx_px := {}
var fx_top := {}
var por_cima := false
var rank := {}
var next_rank := 0

func reset() -> void:
	lab.resize(W * H); lab.fill(0)
	mat.resize(W * H); mat.fill("")
	fixc.resize(W * H); fixc.fill("")
	outc.resize(W * H); outc.fill("")
	fx_px = {}
	fx_top = {}
	por_cima = false
	rank = {}
	next_rank = 0

func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)

func inb(x: int, y: int) -> bool:
	return x >= 0 and y >= 0 and x < W and y < H

func put(x: int, y: int, id: int, m: String) -> void:
	if not inb(x, y) or y > GY:
		return
	if not rank.has(id):
		rank[id] = next_rank
		next_rank += 1
	var i := y * W + x
	lab[i] = id
	mat[i] = m
	fixc[i] = ""

func idat(x: int, y: int) -> int:
	return lab[y * W + x] if inb(x, y) else 0

func hashf(x: int, y: int, s: int) -> float:
	var h := (x * 73856093) ^ (y * 19349663) ^ (s * 83492791)
	return float(absi(h) % 1000) / 1000.0

const BAY := [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]
func bayer(x: int, y: int) -> float:
	return (float(BAY[posmod(y, 4)][posmod(x, 4)]) + 0.5) / 16.0

# ================================================================================================ formas
func ell(id: int, c: Vector2, r: Vector2, rot: float, m: String) -> void:
	var ext := int(ceil(maxf(r.x, r.y))) + 1
	for y in range(int(c.y) - ext, int(c.y) + ext + 1):
		for x in range(int(c.x) - ext, int(c.x) + ext + 1):
			var q := (Vector2(x + 0.5, y + 0.5) - c).rotated(-deg_to_rad(rot))
			if (q.x / r.x) * (q.x / r.x) + (q.y / r.y) * (q.y / r.y) <= 1.0:
				put(x, y, id, m)

func cap(id: int, a: Vector2, b: Vector2, ra: float, rb: float, m: String) -> void:
	var x0 := int(minf(a.x - ra, b.x - rb)) - 1
	var x1 := int(maxf(a.x + ra, b.x + rb)) + 1
	var y0 := int(minf(a.y - ra, b.y - rb)) - 1
	var y1 := int(maxf(a.y + ra, b.y + rb)) + 1
	var d := b - a
	var l2 := maxf(d.length_squared(), 0.001)
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			var p := Vector2(x + 0.5, y + 0.5)
			var t := clampf((p - a).dot(d) / l2, 0.0, 1.0)
			if p.distance_to(a + d * t) <= lerpf(ra, rb, t):
				put(x, y, id, m)

func boxr(id: int, c: Vector2, dir: Vector2, hw: float, hh: float, rr: float, m: String) -> void:
	var u := dir.normalized()
	var v := u.orthogonal()
	var ext := int(ceil(maxf(hw, hh) * 1.5)) + 1
	for y in range(int(c.y) - ext, int(c.y) + ext + 1):
		for x in range(int(c.x) - ext, int(c.x) + ext + 1):
			var p := Vector2(x + 0.5, y + 0.5) - c
			var a := absf(p.dot(u)) - (hw - rr)
			var b := absf(p.dot(v)) - (hh - rr)
			var q := Vector2(maxf(a, 0.0), maxf(b, 0.0))
			if q.length() + minf(maxf(a, b), 0.0) <= rr:
				put(x, y, id, m)

func poly(id: int, pts: Array, m: String) -> void:
	var x0 := 9999.0
	var x1 := -9999.0
	var y0 := 9999.0
	var y1 := -9999.0
	for p: Vector2 in pts:
		x0 = minf(x0, p.x); x1 = maxf(x1, p.x); y0 = minf(y0, p.y); y1 = maxf(y1, p.y)
	var pk := PackedVector2Array(pts)
	for y in range(int(y0) - 1, int(y1) + 2):
		for x in range(int(x0) - 1, int(x1) + 2):
			if Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), pk):
				put(x, y, id, m)

## IK de 2 ossos: devolve [junta, ponta]; s escolhe o lado da dobra.
func ik(a: Vector2, t: Vector2, l1: float, l2: float, s: float) -> Array:
	var d := a.distance_to(t)
	var dv := (t - a).normalized()
	d = clampf(d, absf(l1 - l2) + 0.5, l1 + l2 - 0.05)
	var xx := (d * d + l1 * l1 - l2 * l2) / (2.0 * d)
	var hh := sqrt(maxf(l1 * l1 - xx * xx, 0.0))
	return [a + dv * xx + dv.orthogonal() * hh * s, a + dv * d]

## gira o desenho da cabeça em passos de 90° (anti-horário); devolve as linhas novas
func rot_rows(rows: Array, vezes: int) -> Array:
	var r: Array = rows.duplicate()
	for _k in posmod(vezes, 4):
		var hh := r.size()
		var ww := 0
		for s: String in r:
			ww = maxi(ww, s.length())
		var nr := []
		for c in range(ww - 1, -1, -1):
			var ln := ""
			for y in hh:
				var s2: String = r[y]
				ln += s2[c] if c < s2.length() else "."
			nr.append(ln)
		r = nr
	return r

## cabeça à mão: '#' = pele sombreada, '%' = material base mb sombreado, outros = cor fixa pelo dicionário
func head(id: int, rows: Array, tl: Vector2i, fix: Dictionary, mb := "skin") -> void:
	for r in rows.size():
		var s: String = rows[r]
		for ci in s.length():
			var ch := s[ci]
			if ch == ".":
				continue
			var x := tl.x + ci
			var y := tl.y + r
			if ch == "#":
				put(x, y, id, "skin")
			elif ch == "%":
				put(x, y, id, mb)
			else:
				put(x, y, id, "fix")
				if inb(x, y):
					fixc[y * W + x] = fix[ch]

# ================================================================================================ luz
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

func mask_id(id: int) -> PackedByteArray:
	var m := PackedByteArray()
	m.resize(W * H)
	for i in W * H:
		m[i] = 1 if lab[i] == id else 0
	return m

func mask_all() -> PackedByteArray:
	var m := PackedByteArray()
	m.resize(W * H)
	for i in W * H:
		m[i] = 1 if lab[i] != 0 else 0
	return m

func dcl(d: PackedFloat32Array, xx: int, yy: int, rr: float) -> float:
	if xx < 0 or yy < 0 or xx >= W or yy >= H:
		return 0.0
	return minf(d[yy * W + xx], rr + 1.0)

func light_at(d: PackedFloat32Array, x: int, y: int, rr: float) -> Vector2:
	var a := dcl(d, x + 1, y + 1, rr)
	var b := dcl(d, x - 1, y - 1, rr)
	var c := dcl(d, x + 1, y - 1, rr)
	var e2 := dcl(d, x - 1, y + 1, rr)
	var g := Vector2(dcl(d, x + 1, y, rr) - dcl(d, x - 1, y, rr), dcl(d, x, y + 1, rr) - dcl(d, x, y - 1, rr))
	g += 0.5 * Vector2(a - b, a - b)
	g += 0.5 * Vector2(c - e2, -(c - e2))
	var lam := 0.0
	if g.length() > 0.01:
		lam = (-g.normalized()).dot(LV)
	var e := clampf(1.0 - (d[y * W + x] - 1.0) / rr, 0.0, 1.0)
	e = e * (0.4 + 0.6 * e)
	return Vector2(lam, e)

func shade() -> void:
	var dg := dist_field(mask_all())
	var dl := {}
	var cen := {}
	var ext := {}
	var acc := {}
	for y in H:
		for x in W:
			var id := lab[y * W + x]
			if id == 0:
				continue
			if not acc.has(id):
				acc[id] = [Vector2.ZERO, 0, 9999, -1, 9999, -1]
			var a: Array = acc[id]
			a[0] += Vector2(x, y); a[1] += 1
			a[2] = mini(a[2], x); a[3] = maxi(a[3], x); a[4] = mini(a[4], y); a[5] = maxi(a[5], y)
	for id in acc:
		var a: Array = acc[id]
		cen[id] = a[0] / float(a[1])
		ext[id] = maxf(4.0, 0.5 * minf(float(a[3] - a[2]), float(a[5] - a[4])) + 1.0)
		dl[id] = dist_field(mask_id(id))
	for y in H:
		for x in W:
			var i := y * W + x
			var id := lab[i]
			if id == 0 or mat[i] == "fix":
				continue
			var m := mat[i]
			var rr: float = clampf(ext[id], 3.0, 8.0)
			var ll := light_at(dl[id], x, y, rr)
			var lg := light_at(dg, x, y, 10.0)
			var v := 0.5 + 0.34 * ll.x * ll.y + 0.12 * lg.x * lg.y + float(BIAS.get(m, 0.0))
			v += 0.16 * clampf((Vector2(x, y) - cen[id]).dot(LV) / ext[id], -1.0, 1.0)
			var d: float = (dl[id] as PackedFloat32Array)[i]
			if m in EMISSIVO:
				# brasa: mais clara no MIOLO (luz de dentro), não na borda de cima
				v = 0.35 + 0.18 * clampf(d / 3.0, 0.0, 1.0) + 0.2 * ll.x * ll.y
			elif m in ["horn", "gun"]:
				v = 0.5 + (v - 0.5) * 1.4
				if ll.x > 0.55 and d >= 1.2 and d <= 2.6:
					v += 0.3
			else:
				v += (bayer(x, y) - 0.5) * 0.07
			var ramp: Array = RAMP[m]
			var n := ramp.size()
			var k := clampi(int(v * float(n)), 0, n - 1)
			outc[i] = ramp[k]

func ramp_step(c: String, n: int) -> String:
	for m in RAMP:
		var ramp: Array = RAMP[m]
		var k := ramp.find(c)
		if k >= 0:
			return ramp[clampi(k + n, 0, ramp.size() - 1)]
	return c

func contatos(skip := []) -> void:
	var dk := {}
	for y in H:
		for x in W:
			var i := y * W + x
			var id := lab[i]
			if id == 0 or mat[i] == "fix" or mat[i] in EMISSIVO or id in skip:
				continue
			for o: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var j := idat(x + o.x, y + o.y)
				if j == 0 or j == id or j in skip:
					continue
				if rank[j] > rank[id]:
					dk[i] = 1
					if o.y < 0 and inb(x, y + 1) and lab[i + W] == id:
						dk[i + W] = 1
					break
	for i in dk:
		outc[i] = ramp_step(outc[i], -1)

## luz de brasa: pixels do corpo a até r px de uma parte emissiva ganham um tom quente (rim light de baixo)
func brilho_brasa(r: float) -> void:
	var em := PackedByteArray()
	em.resize(W * H)
	var tem := false
	for i in W * H:
		em[i] = 1 if (lab[i] != 0 and mat[i] in EMISSIVO) else 0
		if em[i] == 1:
			tem = true
	if not tem:
		return
	var inv := PackedByteArray()
	inv.resize(W * H)
	for i in W * H:
		inv[i] = 0 if em[i] == 1 else 1
	var d := dist_field(inv)
	for y in H:
		for x in W:
			var i := y * W + x
			if lab[i] == 0 or em[i] == 1 or mat[i] == "fix":
				continue
			if d[i] <= r and bayer(x, y) < (1.0 - d[i] / (r + 1.0)) * 0.9:
				var c := outc[i]
				if c in ["ink", "d1", "d2"]:
					outc[i] = "r0"
				elif c in ["r0", "br0", "g0", "st0"]:
					outc[i] = "r1"
				elif c in ["r1", "br1", "sk0"]:
					outc[i] = "r2"

## luz DOURADA do relicário cheio: o couro em volta pega reflexo quente (some quando a janela acaba)
func brilho_ouro(c: Vector2, r: float) -> void:
	for y in range(int(c.y - r) - 1, int(c.y + r) + 2):
		for x in range(int(c.x - r) - 1, int(c.x + r) + 2):
			if not inb(x, y):
				continue
			var i := y * W + x
			if lab[i] == 0 or mat[i] == "fix" or lab[i] == P_RELIC:
				continue
			var d := Vector2(x + 0.5, y + 0.5).distance_to(c)
			if d > r or bayer(x, y) > (1.0 - d / r) * 1.1:
				continue
			var cc := outc[i]
			if cc in ["ink", "d1"]:
				outc[i] = "br1"
			elif cc in ["d2", "r0", "br0", "br1"]:
				outc[i] = "br3"
			else:
				outc[i] = "y0"

# ================================================================================================ detalhes
func px(x: int, y: int, c: String, only := -1) -> void:
	if not inb(x, y):
		return
	var i := y * W + x
	if lab[i] == 0 or (only >= 0 and lab[i] != only):
		return
	outc[i] = c
	if mat[i] == "fix":
		fixc[i] = c

func pv(p: Vector2, c: String, only := -1) -> void:
	px(int(floor(p.x)), int(floor(p.y)), c, only)

func linha(a: Vector2, b: Vector2, c: String, only := -1) -> void:
	var n := int(ceil(maxf(absf(b.x - a.x), absf(b.y - a.y))))
	for k in n + 1:
		pv(a.lerp(b, float(k) / maxf(n, 1)), c, only)

## costura de brasa: linha quente com miolo amarelo em pontos (a brasa "sobe" pela costura)
func costura(a: Vector2, b: Vector2, forte: float, only := -1, seed := 1) -> void:
	var n := int(ceil(maxf(absf(b.x - a.x), absf(b.y - a.y))))
	for k in n + 1:
		var t := float(k) / maxf(n, 1)
		var p := a.lerp(b, t)
		var h := hashf(int(p.x), int(p.y), seed)
		var c := "r2"
		if h < forte * 0.45:
			c = "y0"
		elif h < forte * 0.8:
			c = "r3"
		pv(p, c, only)

func fxp(x: int, y: int, c: String) -> void:
	if inb(x, y):
		if por_cima:
			fx_top[Vector2i(x, y)] = c
		else:
			fx_px[Vector2i(x, y)] = c

func traco_fx(a: Vector2, b: Vector2, c: String) -> void:
	var n := int(ceil(maxf(absf(b.x - a.x), absf(b.y - a.y))))
	for k in n + 1:
		var p := a.lerp(b, float(k) / maxf(n, 1))
		fxp(int(p.x), int(p.y), c)

## halo de calor em volta de um ponto (só onde não há corpo): anel pontilhado quente
func halo(c: Vector2, r0: float, r1: float, cores: Array) -> void:
	for y in range(int(c.y - r1) - 1, int(c.y + r1) + 2):
		for x in range(int(c.x - r1) - 1, int(c.x + r1) + 2):
			var dd := Vector2(x + 0.5, y + 0.5).distance_to(c)
			if dd < r0 or dd > r1:
				continue
			var t := (dd - r0) / maxf(r1 - r0, 0.01)
			if bayer(x, y) < (1.0 - t) * 0.75:
				var k := clampi(int(t * cores.size()), 0, cores.size() - 1)
				if not fx_px.has(Vector2i(x, y)):
					fxp(x, y, cores[k])

## faísca de espora (o tilintar): 4 raios curtos em cruz, claro no meio
func tilintar(c: Vector2) -> void:
	for dv in [V(1, 0), V(-1, 0), V(0, 1), V(0, -1)]:
		for t in [2, 3]:
			fxp(int(c.x + dv.x * t), int(c.y + dv.y * t), "y2" if t == 2 else "y0")
	for dv in [V(1, 1), V(-1, -1), V(1, -1), V(-1, 1)]:
		fxp(int(c.x + dv.x * 2), int(c.y + dv.y * 2), "y1")

# ================================================================================================ cabeças à mão
## CAÇADOR (A): rosto magro e curtido, 3/4 para a DIREITA. Cabelo grisalho curto atrás da orelha, barba por fazer,
## cicatriz no malar. O olho de cá tem a pupila de BRASA (o demônio já aparece de leve). A aba do chapéu cobre a testa.
## H cabelo | D sombra da pele | h luz | r sobrancelha | w branco | E pupila em brasa | e olho | n narina | m boca | b barba
## S cicatriz | K sombra da aba
const HEAD_CA := [
	"...HHHKKKKKKKK..",
	"..HHHHKKKKKKKKK.",
	".HHHH##########.",
	".HHH###########.",
	".HH##DD####rrrr.",
	".HH#D##D##wEe#r#",
	".HH#DD#####DD##h",
	"..H##D#######D##h",
	"..H###########Dnh",
	"...###S#######D#.",
	"...##S#######BbB.",
	"....bb######bmmm.",
	".....bBb###bBbb..",
	"......bbBbbBbb...",
	"........bbbb.....",
]
## aviso do SAQUE: queixo baixo, a aba tapa os olhos; só a brasa do olho de cá aparece embaixo da aba
const HEAD_CA_AVISO := [
	"...HHHKKKKKKKK..",
	"..HHHHKKKKKKKKK.",
	".HHHHKKKKKKKKKK.",
	".HHH#KKKKKKKKKK.",
	".HH##DDKKKKKKKKK",
	".HH#D##D##KEKKK#",
	".HH#DD#####DD##h",
	"..H##D#######D##h",
	"..H###########Dnh",
	"...###S#######D#.",
	"...##S#######BbB.",
	"....bb######bmmm.",
	".....bBb###bBbb..",
	"......bbBbbBbb...",
	"........bbbb.....",
]
## golpe: dente cerrado, olho no alvo
const HEAD_CA_GOLPE := [
	"...HHHKKKKKKKK..",
	"..HHHHKKKKKKKKK.",
	".HHHH##########.",
	".HHH#######rrr#.",
	".HH##DD###rrrrr.",
	".HH#D##D##rEe#r#",
	".HH#DD#####DD##h",
	"..H##D#######D##h",
	"..H###########Dnh",
	"...###S#######D#.",
	"...##S#######Bww.",
	"....bb######bmmm.",
	".....bBb###bBbb..",
	"......bbBbbBbb...",
	"........bbbb.....",
]
const FIX_CA := {"H": "g0", "D": "sk0", "h": "sk2", "r": "d1", "w": "cream", "E": "r3", "e": "ink", "n": "br0",
	"m": "br0", "b": "sk0", "B": "d2", "S": "sk2", "K": "br0"}

## DEMÔNIO (A): a mesma cara, maior e de couro escuro. Crânio liso, sobrancelha pesada, maçã alta, queixo quadrado.
## Olhos de brasa inteiros (Y miolo, y anel), boca fechada com um fio de brasa (sério, sem dente à mostra, sem sangue).
## % couro (sombreado) | R ruga funda | Y miolo do olho | y anel do olho | c fio de brasa | n narina | k sombra funda
const HEAD_DA := [
	"......%%%%%%%.....",
	"....%%%%%%%%%%%...",
	"...%%%%%%%%%%%%%..",
	"..%%%%%%%%%%%%%%%.",
	"..%%%%%%%%%%%%%%%.",
	".%%%%%%%%%%RRRRRR%",
	".%%%%%%%%%RyYy%%yY",
	".%%%kk%%%%%RR%%%R%",
	".%%%k%k%%%%%%%%%%%%",
	".%%%kk%%%%%%%%%%%n%",
	"..%%%%%%%%%%%%%%%k.",
	"..%%%%%%%%%%%RRRcR.",
	"...%%%%%%%%%%%%%%..",
	"...k%%%%%%%%%%%%%..",
	"....kk%%%%%%%%%%...",
	"......kkkk%%%%%....",
]
## olhos abertos com mais força (o aviso da mão em brasa)
const HEAD_DA_AVISO := [
	"......%%%%%%%.....",
	"....%%%%%%%%%%%...",
	"...%%%%%%%%%%%%%..",
	"..%%%%%%%%%%%%%%%.",
	"..%%%%%%%%%%RRRRR.",
	".%%%%%%%%%%RyyyRRR",
	".%%%%%%%%%RyYYy%yY",
	".%%%kk%%%%%Ryy%%R%",
	".%%%k%k%%%%%%%%%%%%",
	".%%%kk%%%%%%%%%%%n%",
	"..%%%%%%%%%%%%%%%k.",
	"..%%%%%%%%%%%RRRcR.",
	"...%%%%%%%%%%%%%%..",
	"...k%%%%%%%%%%%%%..",
	"....kk%%%%%%%%%%...",
	"......kkkk%%%%%....",
]
## engoliu a alma: olhos FECHADOS (risco de brasa apagada), queixo um pouco para cima, boca relaxada
const HEAD_DA_FECHA := [
	"......%%%%%%%.....",
	"....%%%%%%%%%%%...",
	"...%%%%%%%%%%%%%..",
	"..%%%%%%%%%%%%%%%.",
	"..%%%%%%%%%%%%%%%.",
	".%%%%%%%%%%RRRRRR%",
	".%%%%%%%%%%%%%%%%%",
	".%%%kk%%%%%cccc%cc",
	".%%%k%k%%%%%%%%%%%%",
	".%%%kk%%%%%%%%%%%n%",
	"..%%%%%%%%%%%%%%%k.",
	"..%%%%%%%%%%%%RRR..",
	"...%%%%%%%%%%%%%%..",
	"...k%%%%%%%%%%%%%..",
	"....kk%%%%%%%%%%...",
	"......kkkk%%%%%....",
]
const FIX_DA := {"R": "ink", "Y": "y2", "y": "y0", "c": "r2", "n": "ink", "k": "d1"}

## PELEGO (B): cara larga, barba cheia ruiva-escura, gorro de pele (o gorro é parte de pelo, fora da grade)
const HEAD_CB := [
	"..................",
	"..................",
	".BB##############.",
	".BB############hh.",
	".BB#DD####rrrr#rr.",
	".BB#D#D###wEe##e#.",
	".BB#DD#########D#.",
	"..B##D#########D##",
	"..BB##########D#n#",
	"..BBbb#####bbbbbb.",
	"..BBbbbbbbbbbmmmb.",
	"...Bbbbbbbbbbbbbb.",
	"....bbbbbbbbbbbbb.",
	".....bbbbbbbbbbb..",
	".......bbbbbbb....",
]
const FIX_CB := {"B": "br1", "D": "sk0", "h": "sk2", "r": "br0", "w": "cream", "E": "r3", "e": "ink", "n": "br0",
	"m": "br0", "b": "br1"}
## demônio-bisão (B): focinho largo, narinas grandes, olhos de brasa pequenos e fundos
const HEAD_DB := [
	"......%%%%%%%.....",
	"....%%%%%%%%%%%...",
	"...%%%%%%%%%%%%%..",
	"..%%%%%%%%%%%%%%%.",
	".%%%%%%%%%%RRRRR%.",
	".%%%%%%%%%RyY%%yR%",
	".%%%%%%%%%%RR%%%%%",
	".%%%%%%%%%%%%%%%%%%",
	".%%%%%%%%%%%%%%k%k%",
	"..%%%%%%%%%%%%%%%%.",
	"..%%%%%%%%%%%Rccc..",
	"...%%%%%%%%%%%%%%..",
	"....%%%%%%%%%%%%...",
	"......%%%%%%%%.....",
]
## CARVOEIRO (C): rosto seco, bigode fino, olho fundo
const HEAD_CC := [
	"..................",
	"..................",
	".HHH#############.",
	".HH############hh.",
	".HH#DD#####rrr#rr.",
	".HH#D#D###wEe##e#.",
	".HH#DD#########D#.",
	"..H##D#########D##",
	"..H###########D#n#",
	"...###########D##.",
	"...######bbbbbbb..",
	"....#########mmm..",
	".....##########...",
	"......########....",
	"........####......",
]
const FIX_CC := {"H": "d2", "D": "sk0", "h": "sk2", "r": "d1", "w": "cream", "E": "r3", "e": "ink", "n": "br0",
	"m": "br0", "b": "d1"}
## demônio de carvão (C): cara de pedra rachada, rachaduras de brasa
const HEAD_DC := [
	"......%%%%%%%.....",
	"....%%%c%%%%%%%...",
	"...%%%%c%%%%%%%%..",
	"..%%%%%%c%%%%%%%%.",
	".%%%%%%%c%%RRRRR%.",
	".%%%%%%%%%RyY%%yY.",
	".%%c%%%%%%%RR%%%%%",
	".%%%c%%%%%%%%%%%%%",
	".%%%%c%%%%%%%%%%n%",
	"..%%%%c%%%%%%%%%%.",
	"..%%%%%%%%%%%Rccc.",
	"...%%%%%%%%%%%%%..",
	"....%%%%%%%%%%%...",
	"......%%%%%%%.....",
]

# ================================================================================================ ids das partes
const P_CAPA_B := 1
const P_PERNA_F := 2
const P_BRACO_F := 3
const P_BOTA_F := 4
const P_QUADRIL := 5
const P_PERNA_N := 6
const P_BOTA_N := 7
const P_TRONCO := 8
const P_COLETE := 9
const P_CINTO := 10
const P_CAPA_N := 11
const P_COLDRE := 12
const P_RELIC := 13
const P_PESCOCO := 14
const P_CABECA := 15
const P_CHAPEU := 16
const P_MAO_F := 17
const P_BRACO_N := 18
const P_ANTEBRACO_N := 19
const P_MAO_N := 20
const P_CHIFRE_F := 21
const P_CHIFRE_N := 22
const P_GOLA := 23
const P_ESPORA := 24
const P_CHAPEU_SOLTO := 25

# ================================================================================================ poses (DIREITA)
## Chaves: hip/hipN/hipF quadril; fN/fF tornozelos (N = perna de cá, na frente no passo; F = de lá); calcN/calcF calcanhar no
## ar; peito [centro, raios, giro]; barriga [centro, raios]; shN/shF ombros; hN/hF alvo das mãos; sN/sF lado da dobra do
## cotovelo; cab canto da cabeça; head variante; pescoco [base, topo]; maoN/maoF "punho" | "aberta" | "garra" | "pende";
## chapeu [centro da aba, giro]; deitado (corpo no chão, cabeça girada).
func forma(f: int) -> void:
	if f == 1:
		COXA = 25.0; CANELA = 25.0; BR = 20.0; AB = 19.0
	else:
		COXA = 28.0; CANELA = 28.0; BR = 24.0; AB = 23.0

func p1_guarda() -> Dictionary:
	return {
		"nome": "F1 GUARDA", "forma": 1,
		"hip": V(78, 96), "hipN": V(81, 97), "hipF": V(74, 96),
		"fN": V(98, 140), "fF": V(60, 140), "calcN": 0.0, "calcF": 0.0,
		"peito": [V(81, 74), V(10.5, 10.0), -6.0], "barriga": [V(79, 87), V(8.5, 7.5)],
		"shN": V(86, 65), "shF": V(75, 63),
		"hN": V(108, 66), "hF": V(100, 58), "sN": -1.0, "sF": -1.0,
		"cab": Vector2i(78, 41), "head": "guarda", "pescoco": [V(83, 61), V(85, 55)],
		"maoN": "punho", "maoF": "punho", "chapeu": [V(88, 42), 0.0],
	}

## AVISO do SAQUE: base de duelo larga e baixa, tronco reto, a mão de cá ABERTA pairando sobre o coldre vazio, a outra
## aberta para trás (equilíbrio), aba baixa tapando os olhos, a espora tilinta. Bem diferente da guarda de punhos altos.
func p1_aviso() -> Dictionary:
	return {
		"nome": "F1 AVISO: MÃO NO COLDRE", "forma": 1,
		"hip": V(78, 100), "hipN": V(82, 101), "hipF": V(74, 100),
		"fN": V(106, 140), "fF": V(52, 140), "calcN": 0.0, "calcF": 0.0,
		"peito": [V(79, 78), V(10.5, 10.0), 2.0], "barriga": [V(78, 91), V(8.5, 7.5)],
		"shN": V(85, 69), "shF": V(73, 67),
		"hN": V(93, 96), "hF": V(54, 92), "sN": 1.0, "sF": 1.0,
		"cab": Vector2i(76, 46), "head": "aviso", "pescoco": [V(81, 65), V(83, 60)],
		"maoN": "aberta", "maoF": "aberta", "chapeu": [V(87, 48), 12.0], "tilintar": true,
	}

## SAQUE: o soco sai DO QUADRIL em arco para cima e para a frente (não é tiro: é um gancho-direto curto e pesado);
## o quadril gira, o pé de trás empurra (calcanhar no ar), o rastro é um ARCO que nasce no coldre.
func p1_saque() -> Dictionary:
	return {
		"nome": "F1 SAQUE (SOCO DO QUADRIL)", "forma": 1,
		"hip": V(82, 98), "hipN": V(86, 99), "hipF": V(78, 98),
		"fN": V(108, 140), "fF": V(56, 136), "calcN": 0.0, "calcF": 1.0,
		"peito": [V(87, 76), V(10.5, 10.0), -16.0], "barriga": [V(84, 89), V(8.5, 7.5)],
		"shN": V(93, 67), "shF": V(80, 64),
		"hN": V(130, 70), "hF": V(96, 64), "sN": -1.0, "sF": -1.0,
		"cab": Vector2i(84, 44), "head": "golpe", "pescoco": [V(89, 63), V(91, 57)],
		"maoN": "punho", "maoF": "punho", "chapeu": [V(94, 45), -4.0], "arco": true,
	}

## TROCA 1: K.O. da fase 1 à vista: caiu de COSTAS (cabeça para trás = esquerda), joelhos para cima, braços abertos;
## o chapéu rola para fora (de pé sobre a aba, girando).
func t1_caido(brasa := false) -> Dictionary:
	return {
		"nome": "TROCA: CAI DE COSTAS" if not brasa else "TROCA: BRASA NAS COSTURAS", "forma": 1,
		"deitado": true, "brasa": brasa,
		"hip": V(78, 136), "hipN": V(80, 137), "hipF": V(76, 135),
		"fN": V(110, 140), "fF": V(104, 138), "calcN": 0.0, "calcF": 0.0,
		"peito": [V(54, 134), V(10.0, 9.5), 90.0], "barriga": [V(68, 136), V(8.0, 8.0)],
		"shN": V(46, 137), "shF": V(44, 131),
		"hN": V(62, 143), "hF": V(24, 143), "sN": -1.0, "sF": 1.0,
		"cab": Vector2i(17, 129), "head": "deitado", "pescoco": [V(40, 136), V(35, 136)],
		"maoN": "pende", "maoF": "pende", "chapeu": null,
		"chapeu_solto": [V(124, 133), -70.0],
	}

## TROCA 3: levanta já DEMÔNIO: um joelho no chão, a mão de brasa apoiada no chão, cabeça baixa, chifres à mostra
func t3_levanta() -> Dictionary:
	return {
		"nome": "TROCA: LEVANTA DEMÔNIO", "forma": 2,
		"hip": V(74, 114), "hipN": V(78, 115), "hipF": V(70, 113),
		"fN": V(104, 140), "fF": V(46, 140), "calcN": 0.0, "calcF": 1.0, "joelhoF_chao": true,
		"peito": [V(82, 90), V(14.0, 12.0), -24.0], "barriga": [V(78, 104), V(10.0, 8.5)],
		"shN": V(92, 80), "shF": V(76, 76),
		"hN": V(112, 138), "hF": V(98, 104), "sN": -1.0, "sF": -1.0,
		"cab": Vector2i(88, 62), "head": "guarda", "pescoco": [V(91, 78), V(95, 74)],
		"maoN": "garra_chao", "maoF": "punho", "brasa": true,
	}

func p2_guarda() -> Dictionary:
	return {
		"nome": "F2 GUARDA", "forma": 2,
		"hip": V(78, 90), "hipN": V(82, 91), "hipF": V(73, 90),
		"fN": V(102, 140), "fF": V(55, 140), "calcN": 0.0, "calcF": 0.0,
		"peito": [V(81, 62), V(14.5, 12.5), -8.0], "barriga": [V(79, 79), V(10.5, 9.0)],
		"shN": V(90, 50), "shF": V(72, 47),
		"hN": V(114, 58), "hF": V(104, 48), "sN": -1.0, "sF": -1.0,
		"cab": Vector2i(79, 27), "head": "guarda", "pescoco": [V(85, 47), V(87, 41)],
		"maoN": "punho", "maoF": "punho",
	}

## AVISO da ALMA: a mão de brasa SOBE e ABRE na altura do peito do lutador, dedos abertos, brilho forte; a outra mão
## fica no relicário (o caminho da alma já está dito). Base larga.
func p2_aviso() -> Dictionary:
	return {
		"nome": "F2 AVISO: MÃO EM BRASA ABRE", "forma": 2,
		"hip": V(76, 92), "hipN": V(80, 93), "hipF": V(71, 92),
		"fN": V(104, 140), "fF": V(50, 140), "calcN": 0.0, "calcF": 0.0,
		"peito": [V(78, 64), V(14.5, 12.5), 0.0], "barriga": [V(77, 81), V(10.5, 9.0)],
		"shN": V(88, 52), "shF": V(70, 50),
		"hN": V(118, 60), "hF": V(86, 86), "sN": -1.0, "sF": 1.0, "farFront": true,
		"cab": Vector2i(76, 29), "head": "aviso", "pescoco": [V(82, 49), V(84, 43)],
		"maoN": "aberta", "maoF": "relic",
	}

## AGARRÃO: avança e fecha a mão em brasa no peito do lutador e PUXA: a alma (dourada) vem na mão, na horizontal.
func p2_agarra(alvo: Vector2) -> Dictionary:
	return {
		"nome": "F2 AGARRÃO: PUXA A ALMA", "forma": 2,
		"hip": V(84, 92), "hipN": V(88, 93), "hipF": V(79, 92),
		"fN": V(112, 140), "fF": V(54, 136), "calcN": 0.0, "calcF": 1.0,
		"peito": [V(90, 65), V(14.5, 12.5), -14.0], "barriga": [V(86, 82), V(10.5, 9.0)],
		"shN": V(99, 54), "shF": V(81, 50),
		"hN": alvo, "hF": V(92, 84), "sN": -1.0, "sF": 1.0, "farFront": true,
		"cab": Vector2i(87, 32), "head": "aviso", "pescoco": [V(93, 51), V(95, 45)],
		"maoN": "garra", "maoF": "relic", "alma_mao": true,
	}

## ENGOLIU: 1 s parado, olhos fechados, queixo para cima, a mão no relicário que brilha (a janela do jogador)
func p2_engoliu() -> Dictionary:
	return {
		"nome": "F2 ENGOLIU: 1 S PARADO", "forma": 2,
		"hip": V(78, 90), "hipN": V(82, 91), "hipF": V(73, 90),
		"fN": V(98, 140), "fF": V(58, 140), "calcN": 0.0, "calcF": 0.0,
		"peito": [V(79, 62), V(14.5, 12.5), 4.0], "barriga": [V(78, 79), V(10.5, 9.0)],
		"shN": V(87, 50), "shF": V(70, 48),
		"hN": V(106, 98), "hF": V(62, 92), "sN": 1.0, "sF": 1.0, "farFront": false,
		"cab": Vector2i(76, 26), "head": "fecha", "pescoco": [V(82, 47), V(84, 41)],
		"maoN": "pende", "maoF": "pende", "relic_forte": true,
	}

# ================================================================================================ montagem
## st: "A" | "B" | "C"
func build(st: String, P: Dictionary) -> void:
	reset()
	var f: int = P.forma
	forma(f)
	if st == "B":
		COXA += 1.0; CANELA -= 1.0
	var dem := f == 2
	var deitado: bool = P.get("deitado", false)
	var hip: Vector2 = P.hip
	var peito: Array = P.peito
	var bar: Array = P.barriga
	var pc: Vector2 = peito[0]
	var bv: Vector2 = bar[0]
	# materiais por proposta e forma
	var m_capa := "coat"
	var m_perna := "pants"
	var m_tronco := "shirt"
	var m_pele := "skin"
	var m_braco := "coat"
	if st == "B":
		m_capa = "fur"; m_braco = "fur"; m_perna = "leather"
	elif st == "C":
		m_capa = ""; m_braco = "shirt"; m_tronco = "shirt"
	if dem:
		m_pele = "hide" if st != "C" else "coal"
		m_tronco = m_pele
		m_braco = m_pele
		m_perna = m_pele
		m_capa = "wing" if st != "C" else ""
	# ---- costas: sobretudo (A) / capa de couro rasgada (A demônio) / casaco de pele (B) / juba (B demônio)
	if m_capa != "" and not deitado:
		capa_costas(st, P, dem, m_capa)
	elif deitado and st == "A":
		# sobretudo aberto no chão, por baixo do corpo
		poly(P_CAPA_B, [V(36, 132), V(70, 128), V(96, 131), V(104, 142), V(86, 146), V(40, 146), V(30, 141)], m_capa)
	# ---- perna de lá
	var kF: Array = ik(P.hipF, P.fF, COXA, CANELA, 1.0)
	if P.get("joelhoF_chao", false):
		kF = ik(P.hipF, P.fF, COXA, CANELA, -1.0)
	var rcx := 6.5 if not dem else 8.0
	var rcn := 5.0 if not dem else 6.0
	if st == "B":
		rcx += 1.0; rcn += 0.5
	cap(P_PERNA_F, P.hipF, kF[0], rcx, rcn, m_perna)
	cap(P_PERNA_F, kF[0], kF[1], rcn, rcn - 1.2, m_perna)
	pe(P_BOTA_F, kF[1], P.calcF, dem, st)
	# ---- braço de lá (atrás do tronco, salvo farFront)
	var aF: Array = ik(P.shF, P.hF, BR, AB, P.sF)
	if not P.get("farFront", false):
		braco(P_BRACO_F, P_BRACO_F, P_MAO_F, P.shF, aF, m_braco, m_pele, P.maoF, dem, st, false)
	# ---- quadril e perna de cá
	ell(P_QUADRIL, hip + V(0, 1), V(9.5 if not dem else 12.0, 6.5 if not dem else 7.5), 0 if not deitado else 90, m_perna)
	var kN: Array = ik(P.hipN, P.fN, COXA, CANELA, 1.0)
	if deitado:
		kN = ik(P.hipN, P.fN, COXA, CANELA, -1.0)
		kF = ik(P.hipF, P.fF, COXA, CANELA, -1.0)
	cap(P_PERNA_N, P.hipN, kN[0], rcx + 0.5, rcn + 0.5, m_perna)
	cap(P_PERNA_N, kN[0], kN[1], rcn + 0.5, rcn - 0.8, m_perna)
	pe(P_BOTA_N, kN[1], P.calcN, dem, st)
	# ---- tronco
	if deitado:
		ell(P_TRONCO, bv, bar[1], 90, m_tronco)
		ell(P_TRONCO, pc, peito[1], 0, m_tronco)
	else:
		ell(P_TRONCO, bv, bar[1], 0, m_tronco)
		ell(P_TRONCO, pc, peito[1], peito[2], m_tronco)
		var m_omb := m_tronco
		if not dem and st != "C":
			m_omb = m_braco
		cap(P_TRONCO, P.shN + V(1, 0), P.shF + V(-1, 0), 4.5 if not dem else 6.5, 4.0 if not dem else 6.0, m_omb)
		if dem:
			# peito largo e trapézio: o demônio é mais pesado em cima
			cap(P_TRONCO, P.shF + V(2, -2), (P.pescoco as Array)[1] + V(0, 3), 5.0, 4.0, m_tronco)
			cap(P_TRONCO, P.shN + V(-2, -2), (P.pescoco as Array)[1] + V(2, 3), 5.0, 4.0, m_tronco)
	if not dem:
		# colete (A, C) ou casaco fechado de pele (B)
		if st == "A" or st == "C":
			var o := V(0, 0)
			if deitado:
				poly(P_COLETE, [V(40, 127), V(70, 129), V(74, 144), V(44, 143)], "vest")
			else:
				poly(P_COLETE, [pc + V(-10, -7), pc + V(1, -9), pc + V(8, -3), pc + V(9, 6), bv + V(8, 6), bv + V(-9, 6),
					pc + V(-11, 4)], "vest")
	# cinto
	if deitado:
		cap(P_CINTO, hip + V(-6, -8), hip + V(-6, 8), 2.0, 2.0, "leather")
	else:
		var cl := 10.0 if not dem else 12.5
		cap(P_CINTO, hip + V(-cl, -6), hip + V(cl - 1, -7), 2.2, 2.2, "leather")
	# ---- frente do sobretudo: lapela e aba de cá varrida para trás do coldre (A), casaco de pele (B)
	if not dem and not deitado and st == "A":
		poly(P_CAPA_N, [P.shN + V(-3, -3), P.shN + V(3, -1), pc + V(5, 3), bv + V(1, 3), hip + V(-2, 4), hip + V(-12, 30),
			hip + V(-16, 31), bv + V(-10, 0), pc + V(-9, -2)], "coat")
	elif not dem and not deitado and st == "B":
		poly(P_CAPA_N, [P.shN + V(-4, -3), P.shN + V(5, 0), pc + V(9, 5), bv + V(9, 6), hip + V(8, 14), hip + V(-12, 16),
			bv + V(-12, 0), pc + V(-12, -4)], "fur")
	# ---- coldre vazio e relicário (continuam no demônio: é a mesma pessoa)
	if not deitado:
		coldre(P, dem)
		relicario(hip + V(2 if not dem else 3, -7), dem, P.get("relic_forte", false))
	# ---- pescoço, gola, cabeça, chapéu / chifres
	var pcs: Array = P.pescoco
	cap(P_PESCOCO, pcs[0], pcs[1], 3.5 if not dem else 5.0, 3.0 if not dem else 4.5, m_pele)
	if not dem and st == "A" and not deitado:
		var nb: Vector2 = pcs[0]
		ell(P_GOLA, nb + V(0, 0), V(5.5, 3.2), -10, "lenco")
		poly(P_GOLA, [nb + V(1, 1), nb + V(6, 2), nb + V(3, 8)], "lenco")
	if not dem and st == "B" and not deitado:
		# gola de pelo do casaco
		ell(P_GOLA, (pcs[0] as Vector2) + V(-2, 2), V(9, 4.5), -8, "fur")
	if dem:
		chifres(st, P, false)
	var hr: Array
	var fx: Dictionary
	var mb := "skin"
	if not dem:
		match st:
			"A":
				hr = {"guarda": HEAD_CA, "aviso": HEAD_CA_AVISO, "golpe": HEAD_CA_GOLPE, "deitado": HEAD_CA}[P.head]
				fx = FIX_CA
			"B":
				hr = HEAD_CB; fx = FIX_CB
			_:
				hr = HEAD_CC; fx = FIX_CC
	else:
		mb = m_pele
		match st:
			"A":
				hr = {"guarda": HEAD_DA, "aviso": HEAD_DA_AVISO, "fecha": HEAD_DA_FECHA}[P.head]
				fx = FIX_DA
			"B":
				hr = HEAD_DB; fx = FIX_DA
			_:
				hr = HEAD_DC; fx = FIX_DA
	if deitado:
		hr = rot_rows(hr, 1)
	head(P_CABECA, hr, P.cab, fx, mb)
	if dem:
		chifres(st, P, true)
	elif not deitado and P.get("chapeu") != null:
		chapeu(st, P.chapeu[0], P.chapeu[1], P_CHAPEU)
	if P.get("chapeu_solto") != null:
		chapeu(st, P.chapeu_solto[0], P.chapeu_solto[1], P_CHAPEU_SOLTO)
	# ---- braço de lá na frente (vai ao relicário)
	if P.get("farFront", false):
		braco(P_BRACO_F, P_BRACO_F, P_MAO_F, P.shF, aF, m_braco, m_pele, P.maoF, dem, st, false)
	# ---- braço de cá
	var aN: Array = ik(P.shN, P.hN, BR, AB, P.sN)
	braco(P_BRACO_N, P_ANTEBRACO_N, P_MAO_N, P.shN, aN, m_braco, m_pele, P.maoN, dem, st, true)
	shade()
	contatos()
	brilho_brasa(3.0)
	if P.get("relic_forte", false) and not deitado:
		brilho_ouro(hip + V(3, -7), 10.0)
	detalhes(st, P, dem, aN, aF, kN, kF)

func capa_costas(st: String, P: Dictionary, dem: bool, m: String) -> void:
	var hip: Vector2 = P.hip
	var shF: Vector2 = P.shF
	var shN: Vector2 = P.shN
	if st == "A" and not dem:
		# sobretudo até a canela, abrindo para trás; a barra tem uma fenda no meio (2 abas)
		poly(P_CAPA_B, [shF + V(-4, -2), shN + V(-2, -3), hip + V(4, 2), hip + V(0, 38), hip + V(-9, 40), hip + V(-13, 35),
			hip + V(-20, 41), hip + V(-26, 39), hip + V(-17, 4), shF + V(-7, 8)], m)
	elif st == "A" and dem:
		# o sobretudo virou couro DELE: 2 abas largas presas nos ombros, pendendo como asas fechadas, barra rasgada em pontas
		poly(P_CAPA_B, [shN + V(-4, -6), shF + V(0, -9), shF + V(-7, -21), shF + V(-12, -10), shF + V(-21, 0),
			hip + V(-30, 20), hip + V(-33, 48), hip + V(-25, 40), hip + V(-19, 52), hip + V(-13, 40), hip + V(-7, 48),
			hip + V(-3, 30), hip + V(-4, 6), shN + V(-10, 10)], m)
		# osso da aba (a "vareta" da asa fechada), da ponta ao ombro
		cap(P_CAPA_B, shF + V(-7, -20), shF + V(-4, -6), 1.6, 2.4, "horn")
	elif st == "B" and not dem:
		poly(P_CAPA_B, [shF + V(-6, -4), shN + V(-2, -3), hip + V(8, 4), hip + V(6, 18), hip + V(-14, 20), hip + V(-18, 4),
			shF + V(-10, 8)], m)
	elif st == "B" and dem:
		# juba e corcova de pelo
		ell(P_CAPA_B, shF + V(-2, -6), V(16, 12), -20, m)
		ell(P_CAPA_B, shF + V(-8, 6), V(11, 13), 10, m)

func chapeu(st: String, c: Vector2, giro: float, id: int) -> void:
	var u := Vector2.from_angle(deg_to_rad(giro))
	var up := Vector2(u.y, -u.x)
	if st == "A":
		# aba larga e RETA, copa baixa e redonda com amassado no meio (nada de aba curvada para cima)
		boxr(id, c, u, 17.0, 1.6, 1.4, "felt")
		boxr(id, c + up * 5.0 + u * -1.0, u, 8.5, 4.5, 3.0, "felt")
	elif st == "B":
		# gorro de pele redondo, sem aba
		ell(id, c + up * 3.0, V(10.5, 7.5), giro, "fur")
	else:
		# chapéu-coco: copa em cúpula, aba curta
		boxr(id, c, u, 11.0, 1.4, 1.2, "felt")
		ell(id, c + up * 4.0, V(7.5, 6.0), giro, "felt")

func chifres(st: String, P: Dictionary, frente: bool) -> void:
	var cb: Vector2 = Vector2(P.cab)
	var id := P_CHIFRE_N if frente else P_CHIFRE_F
	var o := V(0, 0) if frente else V(5, -1)
	var pts: Array
	var raios: Array
	if st == "A":
		# par largo que nasce na têmpora, vai para TRÁS e sobe em arco: a silhueta da aba larga do chapéu, agora osso
		if frente:
			pts = [cb + V(7, 4), cb + V(1, 1), cb + V(-6, -1), cb + V(-11, -5), cb + V(-13, -11), cb + V(-11, -16)]
		else:
			pts = [cb + V(12, 3), cb + V(16, 0), cb + V(20, -3), cb + V(23, -8), cb + V(23, -13), cb + V(21, -17)]
		raios = [3.6, 3.2, 2.7, 2.1, 1.5, 0.8]
	elif st == "B":
		# chifres de touro para os lados e para a frente
		pts = [cb + V(7, 4), cb + V(1, 1), cb + V(-6, 0), cb + V(-11, -4), cb + V(-12, -10)]
		raios = [3.6, 3.2, 2.6, 1.9, 1.0]
	else:
		pts = [cb + V(9, 3), cb + V(6, -2), cb + V(5, -7)]
		raios = [2.8, 2.0, 1.0]
	if not frente and st != "A":
		for k in pts.size():
			pts[k] = (pts[k] as Vector2) + o + V(4, 0)
	for k in pts.size() - 1:
		cap(id, pts[k], pts[k + 1], raios[k], raios[k + 1], "horn")

func pe(id: int, ank: Vector2, calc: float, dem: bool, st: String) -> void:
	var m := "boot" if not dem else "horn"
	if calc > 0.5:
		var toe := ank + V(8, 6)
		cap(id, ank + V(-2, 0), toe, 4.0, 2.8, m)
		cap(id, toe + V(-4, 0), toe + V(2, 0), 2.6, 2.6, m)
	elif not dem:
		cap(id, ank + V(0, -3), ank + V(0, 2), 4.2, 4.2, m)
		poly(id, [ank + V(-5, 0), ank + V(4, 0), ank + V(10, 3), ank + V(11, 6), ank + V(-5, 6)], m)
	else:
		# pé de demônio: casco largo partido em dedos com unha escura
		cap(id, ank + V(0, -3), ank + V(0, 2), 5.2, 5.2, m)
		poly(id, [ank + V(-6, 0), ank + V(6, 0), ank + V(13, 4), ank + V(13, 6), ank + V(-6, 6)], m)

## braço: manga + antebraço + mão. Mão: punho | aberta | garra | garra_chao | pende | relic
func braco(id_b: int, id_a: int, id_m: int, sh: Vector2, a: Array, mb: String, mpele: String, mao: String, dem: bool,
		st: String, perto: bool) -> void:
	var el: Vector2 = a[0]
	var wr: Vector2 = a[1]
	var rb := 4.6 if not dem else 6.5
	if st == "B" and not dem:
		rb += 1.0
	cap(id_b, sh, el, rb, rb - 0.6, mb)
	var m_ante := mb
	var brasa_mao: bool = dem and perto and st == "A"
	if brasa_mao:
		# o antebraço vai esquentando até a mão: metade de couro, metade brasa
		cap(id_a, el, el.lerp(wr, 0.72), rb - 0.6, rb - 0.9, mb)
		cap(id_a, el.lerp(wr, 0.72), wr, rb - 0.9, rb - 1.2, "ember")
	else:
		cap(id_a, el, wr, rb - 0.6, rb - 1.2, m_ante)
	if not dem and st != "C":
		# punho da manga (o sobretudo/casaco acaba no pulso, a mão de gente sai dele)
		var dd := (wr - el).normalized()
		cap(id_a, wr - dd * 3.0, wr - dd * 1.0, rb + 0.3, rb + 0.3, mb)
	var mm := mpele
	if brasa_mao:
		mm = "ember"
	mao_forma(id_m, el, wr, mao, mm, dem)

func mao_forma(id: int, el: Vector2, wr: Vector2, mao: String, m: String, dem: bool) -> void:
	var d := (wr - el).normalized()
	var n := d.orthogonal()
	var k := 1.0 if not dem else 1.35
	match mao:
		"punho", "relic":
			ell(id, wr + d * 3.0 * k, V(4.2 * k, 3.8 * k), rad_to_deg(d.angle()), m)
		"pende":
			ell(id, wr + d * 3.0 * k, V(3.8 * k, 2.8 * k), rad_to_deg(d.angle()), m)
			cap(id, wr + d * 4.0 * k, wr + d * 7.5 * k, 1.4 * k, 1.1 * k, m)
		"aberta":
			# palma + 4 dedos abertos em leque + polegar
			var pc := wr + d * 3.0 * k
			ell(id, pc, V(3.6 * k, 3.4 * k), rad_to_deg(d.angle()), m)
			for j in 4:
				var ang := -0.55 + j * 0.37
				var dv := d.rotated(ang)
				cap(id, pc + dv * 2.5 * k, pc + dv * 8.0 * k, 1.25 * k, 1.0 * k, m)
			cap(id, pc - n * 2.5 * k, pc - n * 5.5 * k + d * 3.0 * k, 1.3 * k, 1.0 * k, m)
		"garra":
			# fechada em volta da alma: dedos curvos por cima e por baixo
			var pc2 := wr + d * 3.0 * k
			ell(id, pc2, V(4.0 * k, 3.6 * k), rad_to_deg(d.angle()), m)
			cap(id, pc2 + n * 3.0 * k, pc2 + n * 4.0 * k + d * 6.0 * k, 1.4 * k, 1.1 * k, m)
			cap(id, pc2 - n * 3.0 * k, pc2 - n * 4.0 * k + d * 6.0 * k, 1.4 * k, 1.1 * k, m)
		"garra_chao":
			var pc3 := wr + V(0, -1)
			ell(id, pc3, V(4.6 * k, 3.0 * k), 0, m)
			for j in 3:
				cap(id, pc3 + V(2 + j * 2.5, 1), pc3 + V(5 + j * 3.0, 3), 1.2 * k, 1.0 * k, m)

func coldre(P: Dictionary, dem: bool) -> void:
	var hn: Vector2 = P.hipN
	var s := 1.0 if not dem else 1.2
	var top := hn + V(5 * s, -3 * s)
	# bolsa de couro inclinada, boca aberta em cima (VAZIA: a pistola está na mesa da juíza)
	poly(P_COLDRE, [top + V(-3.5, 0) * s, top + V(3.5, 0) * s, top + V(4.0, 9) * s, top + V(1.5, 15) * s,
		top + V(-1.5, 15) * s, top + V(-3.0, 8) * s], "leather")
	# presilha na coxa
	cap(P_COLDRE, top + V(-4, 11) * s, top + V(4, 12) * s, 0.9, 0.9, "leather")

func relicario(c: Vector2, dem: bool, forte: bool) -> void:
	# medalhão oval de latão na fivela, com tampa e janela: é ali que a alma entra
	var r := V(2.6, 3.2) if not dem else V(3.4, 4.2)
	ell(P_RELIC, c, r, 0, "gold")

func detalhes(st: String, P: Dictionary, dem: bool, aN: Array, aF: Array, kN: Array, kF: Array) -> void:
	var hip: Vector2 = P.hip
	var pc: Vector2 = (P.peito as Array)[0]
	var bv: Vector2 = (P.barriga as Array)[0]
	var deitado: bool = P.get("deitado", false)
	# solas
	for kk in [kF, kN]:
		var ank: Vector2 = kk[1]
		for x in range(int(ank.x) - 6, int(ank.x) + 13):
			px(x, GY, "ink")
	# espora no calcanhar do pé de cá (continua no demônio, agora em brasa)
	if not deitado:
		var ank2: Vector2 = kN[1]
		var sp := ank2 + V(-6, 1)
		ell(P_ESPORA, sp, V(1.6, 1.6), 0, "spur" if not dem else "ember")
		if P.get("tilintar", false):
			tilintar(sp + V(-3, -1))
	if not deitado:
		# relicário: tampa, janela e reflexo
		var rc: Vector2 = hip + V(2 if not dem else 3, -7)
		pv(rc + V(0, -1), "y2" if (dem and P.get("relic_forte", false)) else "y1", P_RELIC)
		pv(rc + V(-1, 0), "br1", P_RELIC)
		if dem:
			pv(rc + V(0, 1), "y1" if P.get("relic_forte", false) else "br3", P_RELIC)
			pv(rc + V(1, 0), "y0", P_RELIC)
			if P.get("relic_forte", false):
				for o in [V(0, 0), V(0, -1), V(1, -1), V(0, 2), V(-1, 1)]:
					pv(rc + o, "y2", P_RELIC)
				halo(rc, 4.5, 11.0, ["y2", "y1", "y0", "br3"])
		# boca do coldre vazio: escura por dentro, borda clara
		var top: Vector2 = (P.hipN as Vector2) + V(5, -3) * (1.0 if not dem else 1.2)
		for xx in range(-2, 3):
			pv(top + V(xx, 0), "ink", P_COLDRE)
			pv(top + V(xx, 1), "br0", P_COLDRE)
		pv(top + V(-3, -1), "br2", P_COLDRE); pv(top + V(3, -1), "br2", P_COLDRE)
		# pesponto do coldre
		linha(top + V(0, 3), top + V(1, 10), "br2", P_COLDRE)
	if not dem:
		if st == "A" and not deitado:
			# botões de latão no colete, costuras do sobretudo, poeira na barra
			for k in 3:
				pv(pc + V(4, -2 + k * 4), "y0", P_COLETE)
			linha(pc + V(-8, -6), pc + V(-2, 8), "br0", P_CAPA_N)
			linha(hip + V(-6, 6), hip + V(-12, 28), "br0", P_CAPA_N)
			for x in range(-26, 4):
				var hy := hip.y + 34
				if hashf(x, 3, 4) < 0.5:
					pv(V(hip.x + x, hy + 4 + int(hashf(x, 5, 4) * 3)), "br2", P_CAPA_B)
			# fita do chapéu (couro claro) e amassado da copa
			var ch: Array = P.chapeu
			var c: Vector2 = ch[0]
			var u := Vector2.from_angle(deg_to_rad(ch[1]))
			var up := Vector2(u.y, -u.x)
			linha(c + up * 2.0 + u * -9.0, c + up * 2.0 + u * 7.0, "br1", P_CHAPEU)
			linha(c + up * 7.5 + u * -2.0, c + up * 7.5 + u * 1.0, "d1", P_CHAPEU)
			# vinco da calça
			linha(kN[0] + V(1, 2), kN[1] + V(1, -4), "st0", P_PERNA_N)
		if P.get("brasa", false):
			# a brasa sobe pelas costuras do sobretudo caído (antes do demônio levantar)
			costura(V(38, 133), V(98, 140), 0.6, P_CAPA_B, 3)
			costura(V(42, 128), V(70, 130), 0.5, P_COLETE, 4)
			costura(V(32, 140), V(46, 145), 0.6, P_CAPA_B, 5)
			costura(V(48, 145), V(84, 145), 0.6, P_CAPA_B, 6)
			costura(V(60, 133), V(64, 143), 0.7, P_COLETE, 7)
			# mangas: a costura do braço acende do ombro ao punho
			costura(P.shN, aN[1], 0.6, P_ANTEBRACO_N, 8)
			costura(P.shN, aN[0], 0.6, P_BRACO_N, 9)
			costura(P.shF, aF[0], 0.6, P_BRACO_F, 10)
			costura(aF[0], aF[1], 0.6, P_BRACO_F, 11)
			# a brasa nas pernas da calça e no colete
			costura(kN[0], kN[1], 0.5, P_PERNA_N, 12)
			costura(P.hipN, kN[0], 0.5, P_PERNA_N, 13)
			costura(V(44, 136), V(72, 137), 0.8, P_COLETE, 14)
			# o olho de cá (olhando para cima) acende
			for p in [V(50, 125), V(66, 124), V(84, 128), V(30, 132), V(40, 126), V(74, 126), V(94, 131)]:
				fxp(int(p.x), int(p.y), "r2")
				fxp(int(p.x) + 1, int(p.y) - 2, "y0")
				fxp(int(p.x), int(p.y) - 4, "r1")
		if st == "C" and not deitado:
			# manga arregaçada: dobra clara
			var el: Vector2 = aN[0]
			linha(el + V(-3, 2), el + V(3, 1), "cream", P_ANTEBRACO_N)
	else:
		# rachaduras de brasa nas antigas costuras: lapela no peito, laterais, barra das abas, coxas
		if st == "A":
			var sh: Vector2 = P.shN
			costura(sh + V(-4, 0), pc + V(2, 9), 0.6, P_TRONCO, 1)
			costura(pc + V(2, 9), bv + V(0, 6), 0.5, P_TRONCO, 2)
			costura((P.shF as Vector2) + V(1, 2), pc + V(-8, 6), 0.4, P_TRONCO, 3)
			costura(kN[0] + V(-2, -12), kN[0] + V(0, -2), 0.5, P_PERNA_N, 4)
			costura(kF[0] + V(-2, -10), kF[0] + V(0, -2), 0.4, P_PERNA_F, 5)
			# barra rasgada das abas: brasa por dentro
			var y0 := int(hip.y) + 30
			for y in range(y0, GY):
				for x in range(int(hip.x) - 34, int(hip.x) - 2):
					if idat(x, y) == P_CAPA_B and idat(x, y + 1) != P_CAPA_B:
						px(x, y, "r2" if hashf(x, y, 9) < 0.6 else "r3", P_CAPA_B)
			costura((P.shF as Vector2) + V(-10, 8), hip + V(-22, 36), 0.3, P_CAPA_B, 6)
			# braço de cá: veios de brasa do cotovelo à mão
			var el: Vector2 = aN[0]
			costura((P.shN as Vector2) + V(0, 3), el, 0.4, P_BRACO_N, 7)
		elif st == "C":
			for k in 18:
				var a := V(hip.x - 14 + hashf(k, 1, 3) * 30, hip.y - 44 + hashf(k, 2, 3) * 80)
				var b := a + V(-3 + hashf(k, 4, 3) * 6, 6 + hashf(k, 5, 3) * 6)
				costura(a, b, 0.5, -1, k)
		elif st == "B":
			costura(pc + V(-4, -6), pc + V(4, 8), 0.4, P_TRONCO, 1)
	# brasa com crosta: placas escuras de carvão e pontos acesos (lê como brasa, não como luva vermelha)
	if dem and st == "A":
		for y in H:
			for x in W:
				var i := y * W + x
				if lab[i] == 0 or mat[i] != "ember":
					continue
				var hh := hashf(x / 2, y / 2, 21)
				if hh < 0.22:
					outc[i] = "r0" if hashf(x, y, 22) < 0.6 else "d2"
				elif hh > 0.9:
					outc[i] = "y0"
	# mão de brasa: miolo claro e calor em volta
	if dem and st == "A":
		var el2: Vector2 = aN[0]
		var wr: Vector2 = aN[1]
		var d := (wr - el2).normalized()
		var pcm := wr + d * 4.0
		match P.maoN:
			"aberta":
				for o in [V(0, 0), V(1, 0), V(0, 1), V(-1, 0), V(0, -1)]:
					pv(pcm + o, "y2", P_MAO_N)
				for j in 4:
					var dv := d.rotated(-0.55 + j * 0.37)
					pv(pcm + dv * 6.0, "y1", P_MAO_N)
					pv(pcm + dv * 9.5, "y2", P_MAO_N)
				halo(pcm + d * 4.0, 8.0, 16.0, ["y1", "y0", "r3", "r2"])
			"garra":
				pv(pcm, "y1", P_MAO_N)
				halo(pcm + d * 4.0, 6.0, 9.0, ["r3", "r2"])
			"garra_chao":
				halo(wr + V(4, 2), 5.0, 10.0, ["r3", "r2", "r1"])
			_:
				pv(pcm, "y1", P_MAO_N)
				halo(pcm, 5.5, 8.0, ["r2", "r1"])
	# SAQUE: rastro em ARCO saindo do coldre até o punho (é soco, não é tiro: curva, sem linha reta na frente do punho)
	if P.get("arco", false):
		var wr2: Vector2 = aN[1]
		var a0: Vector2 = (P.hipN as Vector2) + V(6, -2)
		var ctrl := a0 + V(10, 6)
		for k in 5:
			var off := V(0, -3.0 + k * 1.5)
			for t in range(0, 61):
				var tt := float(t) / 60.0
				var p := (a0 + off).lerp(ctrl + off, tt).lerp(ctrl.lerp(wr2 + V(-7, 0) + off * 0.3, tt), tt)
				var ini: float = [0.35, 0.15, 0.05, 0.15, 0.35][k]
				if tt < ini or tt > 0.95:
					continue
				var cor: String = ["g2", "g3", "white", "cream", "g2"][k]
				if tt < ini + 0.12 and bayer(int(p.x), int(p.y)) > 0.5:
					continue
				fxp(int(p.x), int(p.y), cor)
		# poeira levantada pelo pé de trás
		var bk: Vector2 = kF[1]
		for j in 6:
			fxp(int(bk.x) - 6 - j * 2, GY - 1 - (j % 2), "g2" if j % 2 == 0 else "g1")
	# alma na mão (agarrão): bola dourada quente presa nos dedos
	if P.get("alma_mao", false):
		var el3: Vector2 = aN[0]
		var wr3: Vector2 = aN[1]
		var d3 := (wr3 - el3).normalized()
		alma(wr3 + d3 * 9.0, true)

## a alma: bola dourada e quente com miolo claro e borda pontilhada (nunca lilás, nunca preta, nunca recortada)
func alma(c: Vector2, top := true) -> void:
	por_cima = top
	for y in range(int(c.y) - 7, int(c.y) + 8):
		for x in range(int(c.x) - 7, int(c.x) + 8):
			var dd := Vector2(x + 0.5, y + 0.5).distance_to(c)
			var cor := ""
			if dd <= 1.6:
				cor = "white"
			elif dd <= 2.8:
				cor = "y2"
			elif dd <= 4.0:
				cor = "y1"
			elif dd <= 5.0:
				cor = "y0"
			elif dd <= 6.6 and bayer(x, y) < 0.45:
				cor = "y0" if dd < 5.8 else "br3"
			if cor != "":
				fxp(x, y, cor)
	por_cima = false

func render() -> Image:
	var im := Image.create_empty(W, H, false, Image.FORMAT_RGBA8)
	for y in H:
		for x in W:
			var i := y * W + x
			if lab[i] == 0:
				continue
			var c := fixc[i] if mat[i] == "fix" else outc[i]
			if c == "":
				c = "g1"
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
	for k in fx_top:
		var p: Vector2i = k
		im.set_pixel(p.x, p.y, L.col(fx_top[k]))
	return im

func silhueta() -> Image:
	var s := Image.create_empty(W, H, false, Image.FORMAT_RGBA8)
	for y in H:
		for x in W:
			if lab[y * W + x] != 0:
				s.set_pixel(x, y, L.col("ink"))
	return s

# ================================================================================================ objeto de cena: a pistola na mesa
## Pistola NOSSA: metal escuro, simples, cabo de madeira escura liso (nada de cabo claro trabalhado). 12x6.
## derrete = 0 (inteira), 1 (brasa derretendo, pingando na mesa)
func pistola(derrete: int) -> Image:
	var im := Image.create_empty(14, 9, false, Image.FORMAT_RGBA8)
	var rows := [
		"..............",
		".sssssssssss..",
		".SSSSSSSSSSSs.",
		"..SSSSSSdd....",
		"..wwwS..d.....",
		"..www.........",
		"..www.........",
		"..............",
		"..............",
	]
	if derrete == 1:
		rows = [
			"..............",
			"....r.........",
			".rrRRRYRRrr...",
			"..RRYYYRRr....",
			"..rRRRRRr.....",
			"..r.rRRrr.....",
			"..R..r..R.....",
			"..r.....r.....",
			"..............",
		]
	var cor := {"s": "st1", "S": "st0", "d": "d1", "w": "br0", "r": "r1", "R": "r2", "Y": "y0"}
	for y in rows.size():
		var s: String = rows[y]
		for x in s.length():
			if s[x] != ".":
				im.set_pixel(x, y, L.col(cor[s[x]]))
	# contorno
	var out := im.duplicate()
	for y in 9:
		for x in 14:
			if im.get_pixel(x, y).a > 0.0:
				continue
			for o: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var xx := x + o.x
				var yy := y + o.y
				if xx >= 0 and yy >= 0 and xx < 14 and yy < 9 and im.get_pixel(xx, yy).a > 0.0:
					out.set_pixel(x, y, L.col("ink"))
					break
	return out
