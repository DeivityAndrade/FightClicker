extends RefCounted
## Fase 10e2 (Artista de Personagens): BIBLIOTECA DA FOLHA do DONO DO TORNEIO (parte da v3 aprovada, "legal"), proposta A "O SOBRETUDO" (escolhida pelo dono).
## A v1 (tools/art/demonio10e2_lib.gd) fica intacta: é o "antes" da prancha. Pedido do dono sobre a v1: "ele e o demônio
## podem ser muito mais bem feitos; arrume principalmente o chapéu, achei muito artificial". Mesma ideia, mesmas peças e
## cores-base; o que muda é desenho e acabamento:
##   - chapéu de feltro DESENHADO À MÃO (copa com vinco, fita, aba com espessura que sobe nas pontas e desce na frente,
##     sombra embaixo da aba), abaixado por cisalhamento no aviso, rolando de pé sobre a aba na troca;
##   - sobretudo: o tronco é o sobretudo (ombro com volume, gola virada baixa, lapela dobrada), a barra nasce na cintura
##     e cai com peso em painéis com dobra e poeira na barra, a aba de cá varrida para trás do coldre mostra a perna;
##   - rosto do caçador à mão para 1x: sombra da aba nos olhos, olho de brasa que lê no escuro, barba pontilhada;
##   - mãos com dedos (punho com nós e polegar, mão aberta em 2 falanges, unha escura no demônio, brasa com crosta);
##   - demônio: cabeça maior (21x18), trapézio e deltoide, peito e abdome, chifres que repetem a ABA NOVA (correm na
##     horizontal e a ponta sobe) com anéis, brilho e ponta quente, asas de couro com varetas e gomos (menores que a capa
##     da v1), luz de recorte da brasa na borda de trás e de baixo.
## Mesmo motor do urso v2 e da PRENSA; só as 45 cores da paleta (pixel_lib.gd), sem modulate.
## v3 (polimento sobre a v2, que fica intacta como "antes"): sobretudo largo em trapézio com dobras longas e forro escuro
## (nada de franja), frente comprida até a canela; punho de brasa = crosta escura com DEDOS e NÓS, luz só nas fendas;
## asas mais largas com varetas de osso e gomos fundos; anéis irregulares nos chifres; antebraço e manga com forma;
## rosto do caçador com tons fixos (sem "massinha"); caído mais legível.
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
	"char": ["ink", "d1", "d2", "r0"],
	"bone": ["ink", "d1", "d2", "g0"],
	"lining": ["ink", "d1", "br0"],
	"hair": ["d1", "d2", "g0", "g1", "g2"],
	"fur": ["br0", "br1", "br2", "br3", "cream"],
	"coal": ["ink", "d1", "d2", "g0"],
	"gun": ["ink", "d1", "st0", "st1"],
	"spur": ["d1", "st1", "st2", "st3"],
}
const BIAS := {"bone": -0.05, "skin": 0.1, "shirt": 0.05, "ember": 0.15, "hide": -0.1, "wing": -0.14}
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
		if apagado:
			c = "r1" if h < forte * 0.6 else "r0"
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

# ================================================================================================ CHAPÉU (à mão)
## Feltro de couro gasto, 3/4 para a DIREITA (a frente do rosto à direita). Desenhado pixel a pixel (não é mais caixa
## sobre caixa): copa com o vinco do meio (2 lóbulos e o sulco descendo pela frente), fita de couro na base, aba com
## espessura que SOBE nas duas pontas e DESCE na frente, a parte de baixo da aba à mostra (escura). Luz de cima e da
## direita do desenho (= esquerda no jogo, depois de espelhar). Âncora (col 18, linha 9) = alto da aba no meio.
## 1 d1 sombra | 2 d2 base | 3 g0 luz | 4 g1 brilho | 5 g2 gasto claro | k ink | b/B/c fita br0/br1/br2 | w gasto br1
const HAT_A := [
	"..............1222....233...........",
	"............1122221.1233344.........",
	"...........11222221112333445........",
	"...........12222222123334445........",
	"...........12222222233334454........",
	"...........1122222223333w44.........",
	"...........1122222222333344.........",
	"...........bbbbBBBBBBBBBcBB.........",
	"..43.......bbbbbBBBBBBBBBBc......34.",
	".12332222222222222222333333333333345",
	"..1122222222222222222333333333334w4k",
	"...k111122222222222222223333333344k.",
	"......kkk1111111111111111222233kk...",
	".....................kk1111111k.....",
]
const HAT_FIX := {"1": "d1", "2": "d2", "3": "g0", "4": "g1", "5": "g2", "k": "ink", "b": "br0", "B": "br1",
	"c": "br2", "w": "br1"}
const HAT_ANC := Vector2i(18, 9)

## shear: a frente da aba desce (>0, chapéu abaixado) ou sobe (<0); rolar: de pé sobre a aba, girando
func chapeu_a(c: Vector2, shear: float, id: int, rolar := false) -> void:
	var rows: Array = HAT_A
	var anc := HAT_ANC
	if rolar:
		rows = rot_rows(HAT_A, 1)
		anc = Vector2i(9, 35 - 18)
	for r in rows.size():
		var s: String = rows[r]
		for ci in s.length():
			var ch := s[ci]
			if ch == ".":
				continue
			var dy := int(round(float(ci - anc.x) * shear)) if not rolar else 0
			var x := int(c.x) - anc.x + ci
			var y := int(c.y) - anc.y + r + dy
			put(x, y, id, "fix")
			if inb(x, y):
				fixc[y * W + x] = HAT_FIX[ch]

# ================================================================================================ cabeças à mão
## CAÇADOR: rosto magro e curtido, 3/4 para a DIREITA, desenhado para ler em 1x. A aba joga sombra na testa e nos olhos
## (linhas 1–4 em sombra), o olho de cá é uma brasa (E amarelo com r vermelho ao lado) que LÊ dentro da sombra, nariz
## comprido com a ponta na luz, maçã do rosto acesa, barba por fazer pontilhada no queixo, cabelo grisalho na nuca,
## orelha, cicatriz clara no malar (no demônio ela vira rachadura de brasa).
## H cabelo g0 | G cabelo claro g1 | K sombra funda br0 | D sombra sk0 | h luz sk2 | r sobrancelha d1 | g branco no escuro g2
## E brasa y0 | e brasa r2 | f olho de lá ink | n narina br0 | m boca br0 | b barba sk0 | B barba d2 | S cicatriz sk2
const HEAD_CA := [
	"...HHKKKKKKKKKK..",
	"..HGHKKKKKKKKKKK.",
	".HGHKKDDDDDDDDDK.",
	".HHDDKDDDDDrrrDDr",
	".HHDoDDDDDDgEeDDf",
	".HHoDDooooohDoohh",
	".HHoDoDoooohooohhh",
	"..HoDDooooohooDon",
	"..HHooSoooooooDo.",
	"...HoooSoobBbBbb.",
	"...oobooobBbBmmm.",
	"....bBbbBbBbbbb..",
	".....bBbBbBbbb...",
	"......bbbbbbb....",
]
## aviso do SAQUE: queixo baixo, a aba tapa os olhos; só a brasa do olho de cá fica acesa embaixo da aba
const HEAD_CA_AVISO := [
	"...HHKKKKKKKKKK..",
	"..HGHKKKKKKKKKKK.",
	".HGHKKKKKKKKKKKK.",
	".HHDDKKKKKKKKKKKK",
	".HHDoDDKKKKeEKKKD",
	".HHoDDooooDDDoohh",
	".HHoDoDoooohooohhh",
	"..HoDDooooohooDon",
	"..HHooSoooooooDo.",
	"...HoooSoobBbBbm.",
	"...oobooobBbBbmm.",
	"....bBbbBbBbbbb..",
	".....bBbBbBbbb...",
	"......bbbbbbb....",
]
## golpe: sobrancelha baixa, dentes cerrados
const HEAD_CA_GOLPE := [
	"...HHKKKKKKKKKK..",
	"..HGHKKKKKKKKKKK.",
	".HGHKKDDDDDDrrrK.",
	".HHDDKDDDDDrrrrrr",
	".HHDoDDDDDDrEeDDf",
	".HHoDDooooohDoohh",
	".HHoDoDoooohooohhh",
	"..HoDDooooohooDon",
	"..HHooSoooooooDo.",
	"...HoooSoobBbwww.",
	"...oobooobBbBmmm.",
	"....bBbbBbBbbbb..",
	".....bBbBbBbbb...",
	"......bbbbbbb....",
]
const FIX_CA := {"o": "sk1", "H": "g0", "G": "g1", "K": "br0", "D": "sk0", "h": "sk2", "r": "d1", "g": "g2", "E": "y0", "e": "r2",
	"f": "ink", "n": "br0", "m": "br0", "b": "sk1", "B": "sk0", "S": "sk2", "w": "cream"}

## DEMÔNIO: a mesma cara, maior (21x18) e de couro escuro. Testa larga e lisa, sobrancelha pesada que faz sombra, olho de
## cá grande de brasa (Y miolo, y anel) e o de lá na borda, maçã alta acesa (h), nariz reto, a CICATRIZ do caçador
## virou rachadura de brasa (s), boca fechada e reta com 1 ponto de brasa, queixo quadrado, orelha pontuda para trás.
## % couro | R ruga funda ink | k sombra d1 | h luz r1 | Y y2 | y y0 | s r2 | c r3 | n ink
const HEAD_DA := [
	".......%%%%%%%.......",
	".....%%%%%%%%%%%.....",
	"....%%%%%%%%%%%%%%...",
	"...%%%%%%%%%%%%%%%%..",
	"..k%%%%%%%%%%%%%%%%%.",
	".kk%%%%%%%%%%%RRRRR%.",
	".k%%%%%%%%%%RRRRRRRRR",
	".%%%kk%%%%%%RyYYyRRyY",
	".%%k%%k%%%%%%RyyR%%%R",
	".%%k%%ks%%%%h%%%%%%%%%",
	".%%%kk%s%%%%h%%%%%%%n%",
	"..%%%%%%s%%%%h%%%%%%k.",
	"..%%%%%%%%%%%%%RRRRcR.",
	"..k%%%%%%%%%%%%%%%%%%.",
	"...k%%%%%%%%%%%%%%%%..",
	"....kk%%%%%%%%%%%%%...",
	"......kk%%%%%%%%%%....",
	"........kkkk%%%%%.....",
]
const HEAD_DA_AVISO := [
	".......%%%%%%%.......",
	".....%%%%%%%%%%%.....",
	"....%%%%%%%%%%%%%%...",
	"...%%%%%%%%%%%%%%%%..",
	"..k%%%%%%%%%%%RRRRR%.",
	".kk%%%%%%%%%%RyyyyRR.",
	".k%%%%%%%%%%RyYYYyRyY",
	".%%%kk%%%%%%RyYYyRRyY",
	".%%k%%k%%%%%%RyyR%%%R",
	".%%k%%ks%%%%h%%%%%%%%%",
	".%%%kk%s%%%%h%%%%%%%n%",
	"..%%%%%%s%%%%h%%%%%%k.",
	"..%%%%%%%%%%%%RRRRRcR.",
	"..k%%%%%%%%%%%%%%%%%%.",
	"...k%%%%%%%%%%%%%%%%..",
	"....kk%%%%%%%%%%%%%...",
	"......kk%%%%%%%%%%....",
	"........kkkk%%%%%.....",
]
const HEAD_DA_FECHA := [
	".......%%%%%%%.......",
	".....%%%%%%%%%%%.....",
	"....%%%%%%%%%%%%%%...",
	"...%%%%%%%%%%%%%%%%..",
	"..k%%%%%%%%%%%%%%%%%.",
	".kk%%%%%%%%%%%RRRRR%.",
	".k%%%%%%%%%%%RRRRRRR%",
	".%%%kk%%%%%%%sssss%ss",
	".%%k%%k%%%%%%%%%%%%%R",
	".%%k%%ks%%%%h%%%%%%%%%",
	".%%%kk%s%%%%h%%%%%%%n%",
	"..%%%%%%s%%%%h%%%%%%k.",
	"..%%%%%%%%%%%%%%RRRR..",
	"..k%%%%%%%%%%%%%%%%%%.",
	"...k%%%%%%%%%%%%%%%%..",
	"....kk%%%%%%%%%%%%%...",
	"......kk%%%%%%%%%%....",
	"........kkkk%%%%%.....",
]
const FIX_DA := {"R": "ink", "Y": "y2", "y": "y0", "s": "r2", "c": "r3", "n": "ink", "k": "d1", "h": "r1"}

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
const P_OMBRO_N := 26
const P_LAPELA := 27
const P_ASA := 28
const P_OMBRO_F := 29
const P_EXTRA_PISTOLA := 30

# ================================================================================================ poses (DIREITA)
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
		"maoN": "punho", "maoF": "punho", "chapeu": [V(87, 39), 0.0],
	}

func p1_aviso() -> Dictionary:
	return {
		"nome": "F1 AVISO: MÃO NO COLDRE", "forma": 1,
		"hip": V(78, 100), "hipN": V(82, 101), "hipF": V(74, 100),
		"fN": V(106, 140), "fF": V(52, 140), "calcN": 0.0, "calcF": 0.0,
		"peito": [V(79, 78), V(10.5, 10.0), 2.0], "barriga": [V(78, 91), V(8.5, 7.5)],
		"shN": V(85, 71), "shF": V(74, 69),
		"hN": V(89, 89), "hF": V(108, 84), "sN": -1.0, "sF": -1.0,
		"cab": Vector2i(76, 46), "head": "aviso", "pescoco": [V(81, 65), V(83, 60)],
		"maoN": "aberta", "maoF": "aberta", "chapeu": [V(86, 44), 0.1], "tilintar": true,
	}

func p1_saque() -> Dictionary:
	return {
		"nome": "F1 SAQUE (SOCO DO QUADRIL)", "forma": 1,
		"hip": V(82, 98), "hipN": V(86, 99), "hipF": V(78, 98),
		"fN": V(108, 140), "fF": V(56, 136), "calcN": 0.0, "calcF": 1.0,
		"peito": [V(87, 76), V(10.5, 10.0), -16.0], "barriga": [V(84, 89), V(8.5, 7.5)],
		"shN": V(93, 67), "shF": V(80, 64),
		"hN": V(130, 70), "hF": V(96, 64), "sN": -1.0, "sF": -1.0,
		"cab": Vector2i(84, 44), "head": "golpe", "pescoco": [V(89, 63), V(91, 57)],
		"maoN": "punho", "maoF": "punho", "chapeu": [V(93, 42), -0.05], "arco": true,
	}

func t1_caido(brasa := false) -> Dictionary:
	return {
		"nome": "TROCA: CAI DE COSTAS" if not brasa else "TROCA: BRASA NAS COSTURAS", "forma": 1,
		"deitado": true, "brasa": brasa,
		"hip": V(78, 136), "hipN": V(80, 137), "hipF": V(76, 135),
		"fN": V(106, 141), "fF": V(98, 141), "calcN": 0.0, "calcF": 0.0,
		"peito": [V(54, 134), V(10.0, 9.5), 90.0], "barriga": [V(68, 136), V(8.0, 8.0)],
		"shN": V(46, 137), "shF": V(44, 131),
		"hN": V(62, 143), "hF": V(24, 143), "sN": -1.0, "sF": 1.0,
		"cab": Vector2i(18, 129), "head": "deitado", "pescoco": [V(40, 136), V(35, 136)],
		"maoN": "pende", "maoF": "pende", "chapeu": null,
		"chapeu_solto": [V(126, 128), 0.0],
	}

func t3_levanta() -> Dictionary:
	return {
		"nome": "TROCA: LEVANTA DEMÔNIO", "forma": 2,
		"hip": V(74, 114), "hipN": V(78, 115), "hipF": V(70, 113),
		"fN": V(104, 140), "fF": V(46, 140), "calcN": 0.0, "calcF": 1.0, "joelhoF_chao": true,
		"peito": [V(82, 90), V(14.0, 12.0), -24.0], "barriga": [V(78, 104), V(10.0, 8.5)],
		"shN": V(93, 80), "shF": V(75, 76),
		"hN": V(112, 138), "hF": V(98, 104), "sN": -1.0, "sF": -1.0,
		"cab": Vector2i(87, 61), "head": "guarda", "pescoco": [V(91, 78), V(95, 75)],
		"maoN": "garra_chao", "maoF": "punho", "brasa": true,
	}

func p2_guarda() -> Dictionary:
	return {
		"nome": "F2 GUARDA", "forma": 2,
		"hip": V(78, 90), "hipN": V(82, 91), "hipF": V(73, 90),
		"fN": V(102, 140), "fF": V(55, 140), "calcN": 0.0, "calcF": 0.0,
		"peito": [V(81, 63), V(15.0, 12.5), -8.0], "barriga": [V(79, 79), V(10.5, 9.0)],
		"shN": V(91, 52), "shF": V(71, 49),
		"hN": V(116, 58), "hF": V(105, 47), "sN": -1.0, "sF": -1.0,
		"cab": Vector2i(77, 28), "head": "guarda", "pescoco": [V(85, 48), V(87, 43)],
		"maoN": "punho", "maoF": "punho",
	}

func p2_aviso() -> Dictionary:
	return {
		"nome": "F2 AVISO: MÃO EM BRASA ABRE", "forma": 2,
		"hip": V(76, 92), "hipN": V(80, 93), "hipF": V(71, 92),
		"fN": V(104, 140), "fF": V(50, 140), "calcN": 0.0, "calcF": 0.0,
		"peito": [V(78, 65), V(15.0, 12.5), 0.0], "barriga": [V(77, 81), V(10.5, 9.0)],
		"shN": V(89, 54), "shF": V(69, 51),
		"hN": V(116, 56), "hF": V(86, 86), "sN": -1.0, "sF": 1.0, "farFront": true,
		"cab": Vector2i(74, 30), "head": "aviso", "pescoco": [V(82, 50), V(84, 45)],
		"maoN": "aberta", "maoF": "relic",
	}

func p2_agarra(alvo: Vector2) -> Dictionary:
	return {
		"nome": "F2 AGARRÃO: PUXA A ALMA", "forma": 2,
		"hip": V(84, 92), "hipN": V(88, 93), "hipF": V(79, 92),
		"fN": V(112, 140), "fF": V(54, 136), "calcN": 0.0, "calcF": 1.0,
		"peito": [V(90, 66), V(15.0, 12.5), -14.0], "barriga": [V(86, 82), V(10.5, 9.0)],
		"shN": V(100, 55), "shF": V(80, 51),
		"hN": alvo, "hF": V(92, 84), "sN": -1.0, "sF": 1.0, "farFront": true,
		"cab": Vector2i(86, 32), "head": "aviso", "pescoco": [V(93, 52), V(95, 47)],
		"maoN": "garra", "maoF": "relic", "alma_mao": true,
	}

func p2_engoliu() -> Dictionary:
	return {
		"nome": "F2 ENGOLIU: 1 S PARADO", "forma": 2,
		"hip": V(78, 90), "hipN": V(82, 91), "hipF": V(73, 90),
		"fN": V(98, 140), "fF": V(58, 140), "calcN": 0.0, "calcF": 0.0,
		"peito": [V(79, 63), V(15.0, 12.5), 4.0], "barriga": [V(78, 79), V(10.5, 9.0)],
		"shN": V(88, 52), "shF": V(69, 49),
		"hN": V(106, 98), "hF": V(62, 92), "sN": 1.0, "sF": 1.0, "farFront": false,
		"cab": Vector2i(74, 26), "head": "fecha", "pescoco": [V(82, 47), V(84, 42)],
		"maoN": "pende", "maoF": "pende", "relic_forte": true,
	}

# ================================================================================================ montagem
var maos := []        # [id, centro, dir, normal, tipo, escala, brasa]
var chifre_pts := []  # polilinhas dos chifres (para os anéis)
var dobras := []      # dobras do sobretudo/asa: [a, b, id]
var asa_ossos := []
var mangas := []
var ult := {}           # último quadro: aN, aF (para mãos e hit_point no JSON)
var head_rect := Rect2i()
var apagado := false    # K.O. final: a brasa se apaga

func build(st: String, P: Dictionary) -> void:
	reset()
	maos = []
	chifre_pts = []
	dobras = []
	asa_ossos = []
	mangas = []
	var f: int = P.forma
	forma(f)
	var dem := f == 2
	var deitado: bool = P.get("deitado", false)
	apagado = P.get("apagado", false)
	if not P.has("head"):
		P["head"] = "guarda"
	if not P.has("cab"):
		var tp: Vector2 = (P.pescoco as Array)[1]
		P["cab"] = Vector2i(tp + (V(-7, -14) if f == 1 else V(-10, -15)))
	if f == 1 and not deitado and not P.has("chapeu"):
		P["chapeu"] = [Vector2(P.cab) + V(9, -2), float(P.get("shear", 0.0))]
	for kk in ["calcN", "calcF"]:
		if not P.has(kk):
			P[kk] = 0.0
	for kk in [["sN", -1.0], ["sF", -1.0], ["maoN", "punho"], ["maoF", "punho"]]:
		if not P.has(kk[0]):
			P[kk[0]] = kk[1]
	var hip: Vector2 = P.hip
	var peito: Array = P.peito
	var bar: Array = P.barriga
	var pc: Vector2 = peito[0]
	var bv: Vector2 = bar[0]
	var m_pele := "skin" if not dem else "hide"
	var m_perna := "pants" if not dem else "hide"
	var m_braco := "coat" if not dem else "hide"
	# ---- costas: barra do sobretudo (caçador) / asas de couro (demônio)
	if deitado and dem:
		var hp0: Vector2 = P.hip
		poly(P_ASA, [hp0 + V(-62, 2), hp0 + V(-44, -10), hp0 + V(-20, -8), hp0 + V(4, 4), hp0 + V(8, 12), hp0 + V(-70, 12)], "wing")
		for xx in [-58, -44, -30, -16]:
			cap(P_ASA, hp0 + V(-36, -6), hp0 + V(xx, 11), 1.3, 0.6, "bone")
	elif deitado:
		poly(P_CAPA_B, [V(30, 134), V(48, 126), V(72, 127), V(92, 129), V(108, 141), V(112, 146), V(26, 146), V(22, 142)], "coat")
		dobras.append([V(50, 131), V(46, 145), P_CAPA_B])
		dobras.append([V(70, 131), V(72, 145), P_CAPA_B])
		dobras.append([V(90, 133), V(96, 145), P_CAPA_B])
	elif not dem:
		saia_costas(P)
	elif P.get("asa", true):
		asas(P)
	# ---- perna de lá
	var kF: Array = ik(P.hipF, P.fF, COXA, CANELA, 1.0)
	if P.get("joelhoF_chao", false):
		kF = ik(P.hipF, P.fF, COXA, CANELA, -1.0)
	var rcx := 6.5 if not dem else 8.5
	var rcn := 5.0 if not dem else 6.0
	cap(P_PERNA_F, P.hipF, kF[0], rcx, rcn, m_perna)
	cap(P_PERNA_F, kF[0], kF[1], rcn, rcn - 1.4, m_perna)
	if dem:
		# panturrilha
		ell(P_PERNA_F, (kF[0] as Vector2).lerp(kF[1], 0.35), V(rcn + 0.5, 4.0), rad_to_deg(((kF[1] as Vector2) - kF[0]).angle()), m_perna)
	pe(P_BOTA_F, kF[1], P.calcF, dem)
	# ---- braço de lá
	var aF: Array = ik(P.shF, P.hF, BR, AB, P.sF)
	if not P.get("farFront", false):
		braco(P_BRACO_F, P_BRACO_F, P_MAO_F, P.shF, aF, m_braco, m_pele, P.maoF, dem, false)
	# ---- quadril, aba de cá do sobretudo (varrida para trás do coldre), perna de cá
	ell(P_QUADRIL, hip + V(0, 1), V(9.5 if not dem else 12.0, 6.5 if not dem else 7.5), 0 if not deitado else 90, m_perna)
	if not dem and not deitado:
		aba_frente(P)
	var kN: Array = ik(P.hipN, P.fN, COXA, CANELA, -1.0 if P.get("joelhoN_chao", false) else 1.0)
	cap(P_PERNA_N, P.hipN, kN[0], rcx + 0.5, rcn + 0.5, m_perna)
	cap(P_PERNA_N, kN[0], kN[1], rcn + 0.5, rcn - 1.0, m_perna)
	if dem:
		ell(P_PERNA_N, (kN[0] as Vector2).lerp(kN[1], 0.35), V(rcn + 1.0, 4.4), rad_to_deg(((kN[1] as Vector2) - kN[0]).angle()), m_perna)
		# joelho marcado
		ell(P_PERNA_N, kN[0], V(5.0, 5.0), 0, m_perna)
	pe(P_BOTA_N, kN[1], P.calcN, dem)
	# ---- tronco
	if deitado and dem:
		ell(P_TRONCO, bv, bar[1], 90, m_pele)
		ell(P_TRONCO, pc, peito[1], 90, m_pele)
	elif deitado:
		ell(P_TRONCO, bv, bar[1], 90, "coat")
		ell(P_TRONCO, pc, peito[1], 0, "coat")
		poly(P_COLETE, [V(42, 128), V(70, 130), V(74, 142), V(46, 141)], "vest")
	elif not dem:
		# o tronco é o SOBRETUDO (costas e ombros); a frente aberta mostra colete e camisa
		ell(P_TRONCO, bv, bar[1], 0, "coat")
		ell(P_TRONCO, pc, peito[1], peito[2], "coat")
		cap(P_TRONCO, P.shN + V(1, 0), P.shF + V(-1, 0), 4.8, 4.4, "coat")
		poly(P_COLETE, [pc + V(4, -9), pc + V(8, -7), pc + V(10, -1), pc + V(10, 5), bv + V(8, 6), bv + V(4, 7),
			pc + V(4, 3)], "vest")
		# camisa no decote
		poly(P_GOLA, [pc + V(2, -10), pc + V(7, -8), pc + V(5, -3)], "shirt")
		# lapela: a borda do sobretudo dobrada sobre o peito, larga em cima, afinando até a cintura
		poly(P_LAPELA, [pc + V(-2, -11), pc + V(5, -10), pc + V(8, -4), pc + V(5, 4), bv + V(5, 6), bv + V(1, 7),
			pc + V(-2, 0)], "coat")
	else:
		ell(P_TRONCO, bv, bar[1], 0, m_pele)
		ell(P_TRONCO, pc, peito[1], peito[2], m_pele)
		cap(P_TRONCO, P.shN + V(1, 0), P.shF + V(-1, 0), 7.0, 6.5, m_pele)
		# trapézio alto: a cabeça afunda entre os ombros (peso)
		cap(P_TRONCO, P.shF + V(3, -3), (P.pescoco as Array)[1] + V(0, 4), 5.5, 4.5, m_pele)
		cap(P_TRONCO, P.shN + V(-3, -3), (P.pescoco as Array)[1] + V(2, 4), 5.5, 4.5, m_pele)
		ell(P_OMBRO_F, P.shF + V(-1, 1), V(7.0, 6.5), 0, m_pele)
	# cinto
	if deitado:
		cap(P_CINTO, hip + V(-6, -8), hip + V(-6, 8), 2.0, 2.0, "leather")
	else:
		var cl := 10.0 if not dem else 12.5
		cap(P_CINTO, hip + V(-cl, -6), hip + V(cl - 1, -7), 2.2, 2.2, "leather")
		coldre(P, dem)
		relicario(hip + V(2 if not dem else 3, -7), dem)
	# ---- pescoço, gola, cabeça, chapéu / chifres
	var pcs: Array = P.pescoco
	cap(P_PESCOCO, pcs[0], pcs[1], 3.5 if not dem else 5.5, 3.0 if not dem else 5.0, m_pele)
	if not dem and not deitado:
		# gola virada do sobretudo (baixa, deitada no ombro: nada de gola alta) e o lenço por cima
		var nb: Vector2 = pcs[0]
		poly(P_GOLA, [nb + V(-8, 1), nb + V(-4, -2), nb + V(1, -1), nb + V(3, 2), nb + V(-2, 5), nb + V(-8, 5)], "coat")
		ell(P_GOLA, nb + V(1, 0), V(4.5, 2.8), -10, "lenco")
		poly(P_GOLA, [nb + V(2, 1), nb + V(6, 2), nb + V(4, 8)], "lenco")
	if dem:
		chifres(P, false)
	var hr: Array
	var fx: Dictionary
	var mb := "skin"
	if not dem:
		hr = {"guarda": HEAD_CA, "aviso": HEAD_CA_AVISO, "golpe": HEAD_CA_GOLPE, "deitado": HEAD_CA}[P.head]
		fx = FIX_CA
	else:
		mb = m_pele
		hr = {"guarda": HEAD_DA, "aviso": HEAD_DA_AVISO, "golpe": HEAD_DA_AVISO, "deitado": HEAD_DA, "fecha": HEAD_DA_FECHA}[P.head]
		fx = FIX_DA
	if apagado and dem:
		hr = HEAD_DA_FECHA
	if deitado:
		hr = rot_rows(hr, 1)
	head(P_CABECA, hr, P.cab, fx, mb)
	var hw := 0
	for r0: String in hr:
		hw = maxi(hw, r0.length())
	head_rect = Rect2i(P.cab, Vector2i(hw, hr.size()))
	if dem:
		chifres(P, true)
	elif not deitado and P.get("chapeu") != null:
		chapeu_a(P.chapeu[0], P.chapeu[1], P_CHAPEU)
	if P.get("chapeu_solto") != null:
		var cs: Array = P.chapeu_solto
		chapeu_a(cs[0], 0.0, P_CHAPEU_SOLTO, cs.size() < 3 or cs[2] == "rola")
	# ---- braço de lá na frente
	if P.get("farFront", false):
		braco(P_BRACO_F, P_BRACO_F, P_MAO_F, P.shF, aF, m_braco, m_pele, P.maoF, dem, false)
	# ---- braço de cá
	var aN: Array = ik(P.shN, P.hN, BR, AB, P.sN)
	braco(P_BRACO_N, P_ANTEBRACO_N, P_MAO_N, P.shN, aN, m_braco, m_pele, P.maoN, dem, true)
	if P.get("pistola_mao", "") != "":
		var qual: int = P_MAO_N if P.pistola_mao == "N" else P_MAO_F
		for mo in maos:
			if mo[0] == qual:
				var c0: Vector2 = mo[1]
				var d0: Vector2 = mo[2]
				# segura pelo CANO: o cano sai da mão para baixo, o cabo liso fica pendurado embaixo (nada apontado)
				cap(P_EXTRA_PISTOLA, c0 + d0 * 1.0, c0 + d0 * 6.0, 1.2, 1.2, "gun")
				cap(P_EXTRA_PISTOLA, c0 + d0 * 6.0, c0 + d0 * 6.0 + d0.orthogonal() * 4.0 + d0 * 2.0, 1.6, 1.4, "leather")
	# ombro de cá por cima da manga: volume (caçador = ombro do sobretudo; demônio = deltoide)
	if not deitado:
		if not dem:
			ell(P_OMBRO_N, P.shN + V(0, 0), V(5.5, 4.6), -15, "coat")
		else:
			ell(P_OMBRO_N, P.shN + V(0, 1), V(8.0, 7.0), -20, m_pele)
	shade()
	contatos()
	if dem:
		recorte_brasa()
	if not apagado:
		brilho_brasa(3.0)
	if P.get("relic_forte", false) and not deitado:
		brilho_ouro(hip + V(3, -7), 10.0)
	detalhes(P, dem, aN, aF, kN, kF)
	ult = {"aN": aN, "aF": aF}
	if apagado:
		# K.O. final: a brasa esfria (rachaduras e costuras viram brasa morta); o ouro do cinto fica
		var esfria := {"white": "r1", "y2": "r1", "y1": "r1", "y0": "r1", "r3": "r1", "r2": "r0"}
		for i in W * H:
			if lab[i] != 0 and mat[i] != "gold" and esfria.has(outc[i]):
				outc[i] = esfria[outc[i]]
		fx_px.clear()
		fx_top.clear()

## barra de trás do sobretudo: nasce na cintura, cai com peso para trás da perna de lá, abre em 3 painéis com dobra,
## barra irregular com poeira. Deixa a perna de cá à mostra (a abertura).
func saia_costas(P: Dictionary) -> void:
	var hip: Vector2 = P.hip
	# pano largo e pesado: trapézio que abre para trás; barra levemente ondulada (sem serrilha)
	var pts := [hip + V(-10, -9), hip + V(-15, 6), hip + V(-25, 20), hip + V(-36, 34), hip + V(-42, 42),
		hip + V(-34, 43), hip + V(-24, 42), hip + V(-14, 43), hip + V(-4, 42), hip + V(2, 41),
		hip + V(2, 22), hip + V(3, 6), hip + V(2, -8)]
	poly(P_CAPA_B, pts, "coat")
	# forro escuro: o lado de dentro aparece onde o pano se abre, atrás da perna de lá
	poly(P_COLETE + 100, [hip + V(-6, 14), hip + V(1, 18), hip + V(2, 41), hip + V(-6, 42), hip + V(-12, 30)], "lining")
	for f in [[V(-9, 2), V(-36, 41)], [V(-7, 4), V(-26, 41)], [V(-4, 6), V(-16, 42)]]:
		dobras.append([hip + f[0], hip + f[1], P_CAPA_B])

## aba de cá: comprida até a canela, varrida para trás do coldre; cobre a coxa de lá e deixa a perna de cá à mostra
func aba_frente(P: Dictionary) -> void:
	var hip: Vector2 = P.hip
	poly(P_CAPA_N, [hip + V(-3, -8), hip + V(7, -7), hip + V(6, 6), hip + V(2, 22), hip + V(-1, 43), hip + V(-9, 44),
		hip + V(-16, 42), hip + V(-14, 22), hip + V(-10, 2)], "coat")
	dobras.append([hip + V(3, -2), hip + V(-5, 42), P_CAPA_N])
	dobras.append([hip + V(-3, 2), hip + V(-12, 41), P_CAPA_N])

## asa de couro: 4 varetas de osso que saem da ponta acima do ombro e abrem em leque para trás; entre elas, gomos fundos
func asas(P: Dictionary) -> void:
	var hip: Vector2 = P.hip
	var shF: Vector2 = P.shF
	var shN: Vector2 = P.shN
	var topo := shF + V(-5, -18)
	var fins := [hip + V(-31, 4), hip + V(-33, 24), hip + V(-24, 36), hip + V(-12, 34)]
	var pts := [shN + V(-6, -4), shF + V(1, -8), topo, topo + V(-6, 4), shF + V(-20, -2), fins[0]]
	for k in range(1, fins.size()):
		var a: Vector2 = fins[k - 1]
		var b: Vector2 = fins[k]
		var m := (a + b) * 0.5 + (topo - (a + b) * 0.5).normalized() * 7.0
		pts.append(a.lerp(m, 0.55))
		pts.append(m)
		pts.append(m.lerp(b, 0.45))
		pts.append(b)
	pts.append(hip + V(-6, 24))
	pts.append(hip + V(-3, 8))
	pts.append(shN + V(-10, 10))
	poly(P_ASA, pts, "wing")
	asa_ossos = [topo, fins]
	# varetas de osso por cima da membrana, afinando até a ponta
	for k in fins.size():
		cap(P_ASA, topo + V(-1, 2), fins[k], 1.5, 0.6, "bone")
	cap(P_ASA, topo, shF + V(-2, -2), 1.2, 2.6, "bone")

func chifres(P: Dictionary, frente: bool) -> void:
	var cb: Vector2 = Vector2(P.cab)
	var dei: bool = P.get("deitado", false)
	var cen := Vector2.ZERO
	if dei:
		# cabeça girada 90° (rosto para cima): os chifres giram junto em volta do centro da cabeça
		cen = cb + V(9.0, 10.5)
		cb = cen - V(10.5, 9.0)
	var id := P_CHIFRE_N if frente else P_CHIFRE_F
	var pts: Array
	if frente:
		# nasce na têmpora de cá, corre para TRÁS na horizontal (como a aba) e a ponta sobe (como a aba virada)
		pts = [cb + V(8, 5), cb + V(2, 3), cb + V(-5, 2), cb + V(-11, -1), cb + V(-14, -6), cb + V(-14, -12), cb + V(-11, -17)]
	else:
		pts = [cb + V(15, 3), cb + V(20, 2), cb + V(25, 0), cb + V(29, -4), cb + V(30, -9), cb + V(28, -14)]
	var raios := [3.8, 3.5, 3.1, 2.6, 2.0, 1.4, 0.8]
	if dei:
		for k in pts.size():
			pts[k] = cen + ((pts[k] as Vector2) - cen).rotated(-PI / 2.0)
	for k in pts.size() - 1:
		cap(id, pts[k], pts[k + 1], raios[k], raios[k + 1], "horn")
	chifre_pts.append([pts, raios, id])

func pe(id: int, ank: Vector2, calc: float, dem: bool) -> void:
	var m := "boot" if not dem else "horn"
	if calc > 0.5:
		var toe := ank + V(8, 6)
		cap(id, ank + V(-2, 0), toe, 4.0, 2.8, m)
		cap(id, toe + V(-4, 0), toe + V(2, 0), 2.6, 2.6, m)
	elif not dem:
		# bota de cano: cano, salto marcado, bico
		cap(id, ank + V(0, -6), ank + V(0, 1), 4.4, 4.2, m)
		poly(id, [ank + V(-5, 0), ank + V(4, 0), ank + V(10, 3), ank + V(11, 6), ank + V(-1, 6), ank + V(-2, 4), ank + V(-5, 4)], m)
		poly(id, [ank + V(-5, 3), ank + V(-1, 3), ank + V(-1, 6), ank + V(-5, 6)], m)
	else:
		# pé de demônio: casco largo partido em 3 dedos com unha
		cap(id, ank + V(0, -3), ank + V(0, 2), 5.2, 5.2, m)
		poly(id, [ank + V(-6, 0), ank + V(6, 0), ank + V(14, 4), ank + V(14, 6), ank + V(-6, 6)], m)

func braco(id_b: int, id_a: int, id_m: int, sh: Vector2, a: Array, mb: String, mpele: String, mao: String, dem: bool,
		perto: bool) -> void:
	var el: Vector2 = a[0]
	var wr: Vector2 = a[1]
	var dd := (wr - el).normalized()
	var brasa_mao: bool = dem and perto
	if not dem:
		# manga com forma: braço mais cheio no ombro, cotovelo redondo, antebraço afinando, punho da manga largo
		cap(id_b, sh, el, 4.6, 3.7, mb)
		ell(id_b, el, V(3.8, 3.8), 0, mb)
		cap(id_a, el, wr - dd * 2.0, 3.8, 3.0, mb)
		cap(id_a, wr - dd * 3.4, wr - dd * 0.6, 4.2, 4.5, mb)
	else:
		var rb := 6.6
		cap(id_b, sh, el, rb, rb - 0.8, mb)
		ell(id_b, sh.lerp(el, 0.45), V(rb + 0.6, rb - 0.6), rad_to_deg((el - sh).angle()), mb)
		if brasa_mao:
			cap(id_a, el, el.lerp(wr, 0.5), rb - 0.8, rb - 1.2, mb)
			cap(id_a, el.lerp(wr, 0.5), wr, rb - 1.2, rb - 1.6, "char")
		else:
			cap(id_a, el, wr, rb - 0.8, rb - 1.6, mb)
	mangas.append([id_b, id_a, sh, el, wr, dem])
	mao_forma(id_m, el, wr, mao, "char" if brasa_mao else mpele, dem, brasa_mao)

## mãos com DEDOS: punho (4 dedos dobrados + polegar por cima), aberta (palma + 4 dedos em 2 falanges com gomo e polegar),
## garra (dedos curvos em volta da alma), pende (mão solta), garra_chao (apoiada no chão). Demônio: unha escura.
func mao_forma(id: int, el: Vector2, wr: Vector2, mao: String, m: String, dem: bool, brasa: bool) -> void:
	var d := (wr - el).normalized()
	var n := d.orthogonal()
	var k := 1.0 if not dem else 1.35
	var c := wr + d * 3.0 * k
	match mao:
		"punho", "relic":
			ell(id, c, V(4.0 * k, 3.6 * k), rad_to_deg(d.angle()), m)
			# os 4 dedos dobrados: gomos na frente do punho (os nós aparecem no contorno)
			for j in 4:
				ell(id, c + d * 2.4 * k + n * (float(j) - 1.5) * 1.8 * k, V(1.7 * k, 1.3 * k), rad_to_deg(d.angle()), m)
			# polegar dobrado por cima dos dedos
			cap(id, c + n * 2.8 * k - d * 1.0 * k, c + n * 2.2 * k + d * 2.0 * k, 1.4 * k, 1.1 * k, m)
		"pende":
			ell(id, c, V(3.6 * k, 2.8 * k), rad_to_deg(d.angle()), m)
			for j in 3:
				var b := c + d * 2.0 * k + n * (j - 1) * 1.6 * k
				cap(id, b, b + d * 3.5 * k - n * 0.4 * k, 0.95 * k, 0.8 * k, m)
		"aberta":
			ell(id, c, V(3.4 * k, 3.4 * k), rad_to_deg(d.angle()), m)
			for j in 4:
				var ang := -0.78 + j * 0.52
				var dv := d.rotated(ang)
				var b := c + dv * 2.4 * k
				var mm := b + dv * 3.6 * k
				var tip := mm + dv.rotated(0.35) * 3.0 * k
				cap(id, b, mm, 1.15 * k, 1.05 * k, m)
				cap(id, mm, tip, 1.05 * k, 0.8 * k, m)
				if dem:
					cap(id, tip, tip + dv.rotated(0.6) * 2.2, 0.8, 0.4, "horn")
			var pb := c - n * 2.6 * k
			cap(id, pb, pb - n * 2.4 * k + d * 2.6 * k, 1.2 * k, 0.9 * k, m)
		"garra":
			ell(id, c, V(4.0 * k, 3.6 * k), rad_to_deg(d.angle()), m)
			for j in 2:
				var s := 1.0 if j == 0 else -1.0
				var b := c + n * s * 3.0 * k
				var mm := b + d * 4.0 * k + n * s * 1.6 * k
				var tip := mm + d * 3.0 * k - n * s * 1.6 * k
				cap(id, b, mm, 1.3 * k, 1.1 * k, m)
				cap(id, mm, tip, 1.1 * k, 0.8 * k, m)
				if dem:
					cap(id, tip, tip + d * 1.6 - n * s * 1.4, 0.7, 0.4, "horn")
		"garra_chao":
			var c3 := wr + V(0, -1)
			ell(id, c3, V(4.6 * k, 3.0 * k), 0, m)
			for j in 3:
				cap(id, c3 + V(2 + j * 2.5, 1), c3 + V(5 + j * 3.0, 3), 1.2 * k, 1.0 * k, m)
	maos.append([id, c, d, n, mao, k, brasa])

func coldre(P: Dictionary, dem: bool) -> void:
	var hn: Vector2 = P.hipN
	var s := 1.0 if not dem else 1.2
	var top := hn + V(5 * s, -3 * s)
	poly(P_COLDRE, [top + V(-3.5, 0) * s, top + V(3.5, 0) * s, top + V(4.0, 9) * s, top + V(1.5, 15) * s,
		top + V(-1.5, 15) * s, top + V(-3.0, 8) * s], "leather")
	cap(P_COLDRE, top + V(-4, 11) * s, top + V(4, 12) * s, 0.9, 0.9, "leather")

func relicario(c: Vector2, dem: bool) -> void:
	var r := V(2.6, 3.2) if not dem else V(3.4, 4.2)
	ell(P_RELIC, c, r, 0, "gold")

## luz de recorte da brasa: a borda de trás e de baixo do demônio pega um fio quente (o calor dele mesmo, vindo de baixo)
func recorte_brasa() -> void:
	var muda := {}
	for y in H:
		for x in W:
			var i := y * W + x
			if lab[i] == 0 or mat[i] in ["fix", "ember", "gold"]:
				continue
			var fora := idat(x - 1, y) == 0 or idat(x, y + 1) == 0 or idat(x - 1, y + 1) == 0
			if not fora:
				continue
			var c := outc[i]
			if c in ["ink", "d1"]:
				muda[i] = "r0"
			elif c in ["d2", "g0", "r0"]:
				muda[i] = "r1"
	for i in muda:
		outc[i] = muda[i]

func detalhes(P: Dictionary, dem: bool, aN: Array, aF: Array, kN: Array, kF: Array) -> void:
	var hip: Vector2 = P.hip
	var pc: Vector2 = (P.peito as Array)[0]
	var bv: Vector2 = (P.barriga as Array)[0]
	var deitado: bool = P.get("deitado", false)
	# solas
	for kk in [kF, kN]:
		var ank: Vector2 = kk[1]
		for x in range(int(ank.x) - 6, int(ank.x) + 14):
			px(x, GY, "ink")
	# dobras do tecido/membrana: vinco escuro com a borda clara do lado da luz
	for dbr in dobras:
		var a: Vector2 = dbr[0]
		var b: Vector2 = dbr[1]
		var idd: int = dbr[2]
		var n := int(ceil(maxf(absf(b.x - a.x), absf(b.y - a.y))))
		for t in n + 1:
			var p := a.lerp(b, float(t) / maxf(n, 1))
			var x := int(p.x)
			var y := int(p.y)
			if idat(x, y) == idd:
				px(x, y, ramp_step(outc[y * W + x], -1), idd)
			if idat(x + 1, y) == idd and t % 4 == 1:
				px(x + 1, y, ramp_step(outc[y * W + x + 1], 1), idd)
	if not dem and not deitado:
		# poeira na barra do sobretudo: os 4 px de baixo de cada aba clareiam em pontilhado (pó da estrada)
		for idd in [P_CAPA_B, P_CAPA_N]:
			for y in H:
				for x in W:
					if idat(x, y) != idd:
						continue
					var dd := 0
					while dd < 5 and idat(x, y + dd + 1) == idd:
						dd += 1
					if dd < 2 and bayer(x, y) < 0.3 - dd * 0.15:
						px(x, y, "br2", idd)
		# lapela: borda clara dobrada e costura
		linha(pc + V(5, -10), pc + V(8, -4), "br3", P_LAPELA)
		linha(pc + V(8, -4), bv + V(5, 5), "br2", P_LAPELA)
		linha(pc + V(1, -9), pc + V(3, -2), "br0", P_LAPELA)
		# ombro: costura do ombro e luz
		var sh: Vector2 = P.shN
		linha(sh + V(-3, 3), sh + V(3, 4), "br0", P_OMBRO_N)
		# botões de latão no colete e o bolso do relógio
		for k in 3:
			pv(pc + V(6, -4 + k * 4), "y0", P_COLETE)
		# fita do chapéu já é desenhada; vinco da calça e costura da bota
		linha(kN[0] + V(1, 2), kN[1] + V(1, -6), "st0", P_PERNA_N)
		for kk in [kF, kN]:
			var ank2: Vector2 = kk[1]
			pv(ank2 + V(-2, -5), "br2", P_BOTA_N if kk == kN else P_BOTA_F)
			pv(ank2 + V(2, -5), "br2", P_BOTA_N if kk == kN else P_BOTA_F)
	# espora no calcanhar do pé de cá
	if not deitado:
		var sp: Vector2 = (kN[1] as Vector2) + V(-6, 1)
		ell(P_ESPORA, sp, V(1.6, 1.6), 0, "spur" if not dem else "ember")
		px(int(sp.x), int(sp.y), "st3" if not dem else "y0", P_ESPORA)
		if P.get("tilintar", false):
			tilintar(sp + V(-3, -1))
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
		var top: Vector2 = (P.hipN as Vector2) + V(5, -3) * (1.0 if not dem else 1.2)
		for xx in range(-2, 3):
			pv(top + V(xx, 0), "ink", P_COLDRE)
			pv(top + V(xx, 1), "br0", P_COLDRE)
		pv(top + V(-3, -1), "br2", P_COLDRE); pv(top + V(3, -1), "br2", P_COLDRE)
		linha(top + V(0, 3), top + V(1, 10), "br2", P_COLDRE)
	if P.get("brasa", false) and not dem:
		costura(V(38, 134), V(98, 140), 0.6, P_CAPA_B, 3)
		costura(V(44, 136), V(72, 137), 0.8, P_COLETE, 14)
		costura(V(32, 140), V(46, 145), 0.6, P_CAPA_B, 5)
		costura(V(48, 145), V(84, 145), 0.6, P_CAPA_B, 6)
		costura(P.shN, aN[1], 0.6, P_ANTEBRACO_N, 8)
		costura(P.shN, aN[0], 0.6, P_BRACO_N, 9)
		costura(P.shF, aF[0], 0.6, P_BRACO_F, 10)
		costura(aF[0], aF[1], 0.6, P_BRACO_F, 11)
		costura(kN[0], kN[1], 0.5, P_PERNA_N, 12)
		costura(P.hipN, kN[0], 0.5, P_PERNA_N, 13)
		for p in [V(50, 125), V(66, 124), V(84, 128), V(30, 132), V(40, 126), V(74, 126), V(94, 131)]:
			fxp(int(p.x), int(p.y), "r2")
			fxp(int(p.x) + 1, int(p.y) - 2, "y0")
			fxp(int(p.x), int(p.y) - 4, "r1")
	if dem:
		var sh: Vector2 = P.shN
		# peitoral, esterno (a antiga lapela virou rachadura de brasa), abdome
		var pd: float = deg_to_rad((P.peito as Array)[2])
		linha(pc + V(-9, 7).rotated(pd), pc + V(3, 9).rotated(pd), "d1", P_TRONCO)
		linha(pc + V(3, 9).rotated(pd), pc + V(11, 5).rotated(pd), "d1", P_TRONCO)
		linha(pc + V(-6, 6).rotated(pd), pc + V(2, 8).rotated(pd), "r0", P_TRONCO)
		costura((P.pescoco as Array)[0] + V(1, 2), pc + V(3, 9).rotated(pd), 0.6, P_TRONCO, 1)
		costura(pc + V(3, 9).rotated(pd), bv + V(1, 7), 0.5, P_TRONCO, 2)
		for k in 2:
			linha(bv + V(-3, -2 + k * 5), bv + V(6, -3 + k * 5), "d1", P_TRONCO)
		# veias de brasa: ombro de cá ao cotovelo, coxas
		costura(sh + V(0, 4), aN[0], 0.4, P_BRACO_N, 7)
		costura(kN[0] + V(-2, -14), kN[0] + V(0, -3), 0.5, P_PERNA_N, 4)
		costura(kF[0] + V(-2, -12), kF[0] + V(0, -3), 0.4, P_PERNA_F, 5)
		# deltoide: separação do braço
		linha(sh + V(-4, 6), sh + V(3, 7), "d1", P_OMBRO_N)
		# membrana: perto da vareta escurece (dobra), no meio do gomo clareia (pano esticado)
		if asa_ossos.size() == 2:
			var topo2: Vector2 = asa_ossos[0]
			var fins2: Array = asa_ossos[1]
			for y in H:
				for x in W:
					var ii := y * W + x
					if lab[ii] != P_ASA or mat[ii] != "wing":
						continue
					var q := V(x + 0.5, y + 0.5)
					var dmin := 99.0
					for fb: Vector2 in fins2:
						var ab := fb - topo2
						var tt := clampf((q - topo2).dot(ab) / ab.length_squared(), 0.0, 1.0)
						dmin = minf(dmin, q.distance_to(topo2 + ab * tt))
					if dmin < 2.6:
						outc[ii] = ramp_step(outc[ii], -1)
					elif dmin > 5.0 and bayer(x, y) < 0.35:
						outc[ii] = ramp_step(outc[ii], 1)
		# asa: borda dos gomos em brasa fraca e veios na membrana
		if not deitado:
			for y in H:
				for x in W:
					if idat(x, y) == P_ASA and idat(x, y + 1) != P_ASA and mat[y * W + x] == "wing":
						px(x, y, "r1" if hashf(x, y, 9) < 0.6 else "r2", P_ASA)
		# chifres: anéis de crescimento, brilho em cima, ponta quente
		for ch in chifre_pts:
			var pts: Array = ch[0]
			var rr: Array = ch[1]
			var idc: int = ch[2]
			var acc := 0.0
			var prox := 1.5
			for k in pts.size() - 1:
				var a: Vector2 = pts[k]
				var b: Vector2 = pts[k + 1]
				var l := a.distance_to(b)
				var u := (b - a) / maxf(l, 0.01)
				var nn := u.orthogonal()
				var t := 0.0
				while t < l:
					var p := a + u * t
					var r: float = lerpf(rr[k], rr[k + 1], t / l)
					if acc + t >= prox:
						# anel de crescimento: largura e cor variam, às vezes só metade do chifre
						var parte := 0.35 + 0.65 * hashf(int(acc + t), idc, 41)
						linha(p - nn * r, p + nn * r * (2.0 * parte - 1.0), "d1" if hashf(int(acc + t), idc, 42) < 0.6 else "d2", idc)
						prox = acc + t + 2.0 + hashf(int(acc + t), idc, 43) * 3.0
					pv(p + nn * (r - 0.8) * (1.0 if nn.y < 0 else -1.0), "g1" if hashf(int(acc + t), idc, 44) < 0.7 else "g2", idc)
					t += 1.0
				acc += l
			var tip: Vector2 = pts[pts.size() - 1]
			var pre: Vector2 = pts[pts.size() - 2]
			for t2 in 4:
				var p2 := tip.lerp(pre, t2 / 5.0)
				pv(p2, ["y0", "r3", "r2", "r1"][t2], idc)
		# rosto: sombra da sobrancelha
	# mangas do caçador: vinco do cotovelo, costura de baixo, luz em cima
	for mg in mangas:
		if mg[5]:
			continue
		var sh2: Vector2 = mg[2]
		var el4: Vector2 = mg[3]
		var wr4: Vector2 = mg[4]
		var du := (el4 - sh2).normalized()
		var df := (wr4 - el4).normalized()
		linha(el4 - du * 2.0 + du.orthogonal() * 2.0, el4 + df * 2.0 + df.orthogonal() * 2.0, "br0", mg[0])
		linha(el4 + df * 1.0 - df.orthogonal() * 2.5, el4 + df * 4.0 - df.orthogonal() * 2.0, "br0", mg[1])
		linha(wr4 - df * 3.4 + df.orthogonal() * 4.0, wr4 - df * 3.4 - df.orthogonal() * 4.0, "br0", mg[1])
	# mãos: dedos
	for mo in maos:
		var idm: int = mo[0]
		var c: Vector2 = mo[1]
		var d: Vector2 = mo[2]
		var n: Vector2 = mo[3]
		var tipo: String = mo[4]
		var k: float = mo[5]
		var brasa: bool = mo[6]
		if tipo in ["punho", "relic"]:
			# nós dos dedos: 3 separações curtas na frente do punho e a linha dos nós
			for j in [-1.0, 0.0, 1.0]:
				var b: Vector2 = c + d * 1.6 * k + n * j * 1.3 * k
				pv(b, ramp_step_px(b, -1), idm)
				pv(b + d * 1.2 * k, ramp_step_px(b + d * 1.2 * k, -1), idm)
			pv(c + d * 3.2 * k + n * 1.0 * k, ramp_step_px(c + d * 3.2 * k + n * 1.0 * k, 1), idm)
			pv(c + d * 3.2 * k - n * 0.4 * k, ramp_step_px(c + d * 3.2 * k - n * 0.4 * k, 1), idm)
		if brasa:
			# crosta escura de carvão; a luz SÓ nas fendas (rede de rachaduras) e entre os dedos
			var sem := []
			for gy in range(-4, 5):
				for gx in range(-4, 5):
					var o := V(gx * 6.0 + hashf(gx, gy, 31) * 4.0, gy * 6.0 + hashf(gx, gy, 32) * 4.0)
					sem.append(c + o)
			for y in range(int(c.y) - 18, int(c.y) + 19):
				for x in range(int(c.x) - 18, int(c.x) + 19):
					if not inb(x, y):
						continue
					var ii := y * W + x
					if lab[ii] == 0 or mat[ii] != "char" or not (lab[ii] in [idm, P_ANTEBRACO_N]):
						continue
					var q := V(x + 0.5, y + 0.5)
					var d1 := 999.0
					var d2 := 999.0
					for sp: Vector2 in sem:
						var dd2 := q.distance_to(sp)
						if dd2 < d1:
							d2 = d1; d1 = dd2
						elif dd2 < d2:
							d2 = dd2
					var perto_c := q.distance_to(c)
					if d2 - d1 < 0.7 and hashf(int(d1 * 3.0), int(d2 * 3.0), 33) < 0.85:
						px(x, y, "y0" if perto_c < 4.0 * k else ("r3" if perto_c < 8.0 * k else "r2"))
			if tipo in ["punho", "relic"]:
				# fendas entre os dedos (acesas) e a linha dos nós
				for j in 3:
					var b2 := c + d * 2.0 * k + n * (float(j) - 1.0) * 1.8 * k
					pv(b2, "y1", idm)
					pv(b2 + d * 1.0 * k, "y0", idm)
				halo(c, 6.0, 8.0, ["r2", "r1"])
			match tipo:
				"aberta":
					# palma acesa (o aviso) e o veio de cada dedo
					for o in [V(0, 0), V(1, 0), V(0, 1), V(-1, 0), V(0, -1), V(1, 1)]:
						pv(c + o, "y2", idm)
					for j in 4:
						var dv := d.rotated(-0.78 + j * 0.52)
						linha(c + dv * 3.0 * k, c + dv * 6.6 * k, "y0", idm)
						pv(c + dv * 2.0 * k, "y1", idm)
					halo(c + d * 6.0, 10.0, 16.0, ["y1", "y0", "r3", "r2"])
				"garra":
					pv(c, "y1", idm)
					halo(c + d * 4.0, 7.0, 10.0, ["r3", "r2"])
				"garra_chao":
					halo(c + V(4, 2), 6.0, 11.0, ["r3", "r2", "r1"])
				_:
					pass
	# SAQUE: rastro em ARCO saindo do coldre até o punho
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
		var bk: Vector2 = kF[1]
		for j in 6:
			fxp(int(bk.x) - 6 - j * 2, GY - 1 - (j % 2), "g2" if j % 2 == 0 else "g1")
	if P.get("alma_mao", false):
		var el3: Vector2 = aN[0]
		var wr3: Vector2 = aN[1]
		var d3 := (wr3 - el3).normalized()
		alma(wr3 + d3 * 9.0, true)

func ramp_step_px(p: Vector2, n: int) -> String:
	var x := int(floor(p.x))
	var y := int(floor(p.y))
	if not inb(x, y):
		return "ink"
	return ramp_step(outc[y * W + x], n)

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
