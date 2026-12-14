extends RefCounted
## Fase 10d2 (Artista de Personagens): BIBLIOTECA do CIBORGUE "A PRENSA" (proposta A aprovada pelo dono).
## O corpo, as peças, as cores e a guarda canhota são os da amostra aprovada (tools/art/make_conceito_fase10d2_ciborgue.gd,
## docs/arte/mockups/fase10d2_ciborgue_amostra.png). "Aprovado não mexe": aqui só entra o ACABAMENTO pedido:
##   - desgaste do metal preso à peça (não "ferve" entre quadros) e reflexo quente na borda de baixo do metal;
##   - luz de recorte no alto do metal (destaca da plateia);
##   - costura lateral da calça, pesponto do avental, vincos;
##   - vapor mais macio (borda pontilhada);
##   - rosto: pente fino em 1x; a mão de gente um pouco mais à mostra.
## E o que a folha precisa: quadro 176x144 (pivô fixo), torso girado (giro) para cair e deitar, cabeça girada de 90 em 90°.
## As poses (dados) ficam em tools/art/make_sprites_fase10d2_ciborgue.gd e são escritas no espaço da amostra
## (144x136, chão 130); build() desloca tudo por OFF para o quadro da folha.
## Desenho virado para a DIREITA (a folha espelha). Braço de metal = o de cá (o ESQUERDO dele no jogo).

const W := 176
const H := 144
const GY := 138
const OFF := Vector2(16, 8)     # espaço da amostra (144x136, chão 130) -> quadro da folha
const LV := Vector2(0.55, -0.83)

# comprimentos FIXOS (iguais em todos os quadros)
const COXA := 23.0
const CANELA := 23.0
const BR_H := 19.0      # braço humano
const AB_H := 18.0      # antebraço humano
const BR_M := 22.0      # braço de metal
const AB_M := 22.0      # antebraço de metal (até o punho)

var L
var R := ""

func _init(l) -> void:
	L = l

const RAMP := {
	"skin": ["br0", "sk0", "sk1", "sk2"],
	"steel": ["ink", "d1", "st0", "st1", "st2", "st3"],
	"dsteel": ["ink", "d1", "d2", "st0", "st1", "st2"],
	"chrome": ["d1", "st0", "st2", "st3", "white"],
	"hazard": ["br1", "y0", "y1", "y2"],
	"rubber": ["ink", "d1", "d2", "g0"],
	"pants": ["ink", "d1", "b0", "b1"],
	"wrap": ["g1", "g2", "g3", "cream"],
	"leather": ["ink", "d1", "br0", "br1"],
	"glove": ["br1", "br2", "br3", "y0"],
	"boot": ["ink", "br0", "br1", "br2"],
	"copper": ["br0", "br1", "br2", "br3", "y0"],
	"plate": ["g0", "g1", "g2", "g3", "cream", "white"],
	"orange": ["r0", "r1", "r2", "r3"],
	"overall": ["ink", "gr0", "gr1", "gr2"],
	"cap": ["r0", "r1", "r2", "r3"],
	"visor": ["ink", "b0", "b1", "b2"],
	"apron": ["ink", "br0", "br1", "br2"],
}
const METAL := ["steel", "dsteel", "chrome", "plate"]
const BIAS := {"skin": 0.1, "pants": 0.05, "wrap": 0.1}

# ================================================================================================ estado do quadro
var lab := PackedInt32Array()
var mat := PackedStringArray()
var fixc := PackedStringArray()
var outc := PackedStringArray()
var fx_px := {}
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

## caixa girada (punho de metal, placas): centro, meia-largura ao longo de dir, meia-altura, cantos arredondados rr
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

## IK de 2 ossos: devolve [junta, ponta]; s escolhe o lado da dobra (ortogonal de a->alvo).
func ik(a: Vector2, t: Vector2, l1: float, l2: float, s: float) -> Array:
	var d := a.distance_to(t)
	var dv := (t - a).normalized()
	d = clampf(d, absf(l1 - l2) + 0.5, l1 + l2 - 0.05)
	var xx := (d * d + l1 * l1 - l2 * l2) / (2.0 * d)
	var hh := sqrt(maxf(l1 * l1 - xx * xx, 0.0))
	return [a + dv * xx + dv.orthogonal() * hh * s, a + dv * d]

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

var cen_id := {}
func shade() -> void:
	cen_id = {}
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
		cen_id[id] = cen[id]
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
			var ramp: Array = RAMP[m]
			var n := ramp.size()
			if m in METAL:
				v = 0.5 + (v - 0.5) * 1.55
				# brilho de metal: faixa clara perto da borda acesa, reflexo baixo na borda do lado da sombra
				if ll.x > 0.55 and d >= 1.5 and d <= 3.2:
					v += 0.35
				if ll.x < -0.45 and d <= 1.6:
					v = maxf(v, 0.42)
			else:
				v += (bayer(x, y) - 0.5) * 0.07
			var k := clampi(int(v * float(n)), 0, n - 1)
			if m in ["steel", "dsteel"] and k >= n - 1 and not (ll.x > 0.55 and d <= 3.2):
				k = n - 2
			outc[i] = ramp[k]
			if m in ["steel", "chrome"] and ll.x > 0.8 and d >= 1.5 and d <= 2.6 and hashf(x - int(round((cen[id] as Vector2).x)), y - int(round((cen[id] as Vector2).y)), 5 + id) < 0.3:
				outc[i] = "white"

func ramp_step(c: String, n: int) -> String:
	for m in RAMP:
		var ramp: Array = RAMP[m]
		var k := ramp.find(c)
		if k >= 0:
			return ramp[clampi(k + n, 0, ramp.size() - 1)]
	return c

## sombra de contato: a parte de trás escurece encostada na da frente (e um pixel a mais embaixo, a luz vem de cima)
func contatos(skip := []) -> void:
	var dk := {}
	for y in H:
		for x in W:
			var i := y * W + x
			var id := lab[i]
			if id == 0 or mat[i] == "fix" or id in skip:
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

## rebite: luz em cima, sombra embaixo
func rebite(p: Vector2, only := -1) -> void:
	pv(p, "st3", only)
	pv(p + V(0, 1), "d1", only)

## listras de perigo em todos os pixels da parte id dentro da faixa entre as retas (a->b) e larg
func listras(id: int, a: Vector2, b: Vector2, larg: float) -> void:
	var d := (b - a)
	var l := d.length()
	var u := d / l
	var nn := u.orthogonal()
	for y in H:
		for x in W:
			var i := y * W + x
			if lab[i] != id:
				continue
			var p := Vector2(x + 0.5, y + 0.5) - a
			var t := p.dot(u)
			var s := p.dot(nn)
			if t < 0 or t > l or absf(s) > larg:
				continue
			var base := outc[i]
			var k := RAMP["steel"].find(base)
			if k < 0:
				k = RAMP["dsteel"].find(base)
			var lv := clampi(k - 1, 0, 3)
			if posmod(int(floor((x + y) / 3.0)), 2) == 0:
				outc[i] = RAMP["hazard"][lv]
			else:
				outc[i] = ["ink", "ink", "d1", "d2"][lv]

var fx_top := {}
var por_cima := false
func fxp(x: int, y: int, c: String) -> void:
	if inb(x, y):
		if por_cima:
			fx_top[Vector2i(x, y)] = c
		else:
			fx_px[Vector2i(x, y)] = c

## nuvem de vapor (fora do corpo): bolinhas com luz em cima
func vapor(c: Vector2, r: float, seed: int) -> void:
	var bolas := [[V(0, 0), r], [V(r * 0.8, -r * 0.4), r * 0.7], [V(-r * 0.7, -r * 0.3), r * 0.65], [V(r * 0.2, -r * 0.9), r * 0.6]]
	for bb in bolas:
		var cc: Vector2 = c + (bb[0] as Vector2)
		var rr: float = bb[1]
		for y in range(int(cc.y - rr) - 1, int(cc.y + rr) + 2):
			for x in range(int(cc.x - rr) - 1, int(cc.x + rr) + 2):
				var p := Vector2(x + 0.5, y + 0.5) - cc
				if p.length() > rr:
					if p.length() <= rr + 1.0 and bayer(x, y) < 0.35 and not fx_px.has(Vector2i(x, y)):
						fxp(x, y, "g3")
					continue
				var top := (-p.normalized()).dot(V(0.3, -1).normalized()) if p.length() > 0.1 else 0.0
				var cor := "cream" if top < 0.1 else "white"
				if p.length() > rr - 1.2 and top < -0.3:
					cor = "g3"
				fxp(x, y, cor)

func faisca(c: Vector2, n: int, seed: int, rmax := 7.0) -> void:
	for k in n:
		var ang := TAU * hashf(k, 3, seed)
		var ln := 3.0 + (rmax - 3.0) * hashf(k, 7, seed)
		var dv := Vector2.from_angle(ang)
		for t in int(ln):
			var p := c + dv * (1.5 + t)
			fxp(int(p.x), int(p.y), "y2" if t < ln * 0.4 else ("y1" if t < ln * 0.75 else "y0"))
	fxp(int(c.x), int(c.y), "white")

func traco_fx(a: Vector2, b: Vector2, c: String) -> void:
	var n := int(ceil(maxf(absf(b.x - a.x), absf(b.y - a.y))))
	for k in n + 1:
		var p := a.lerp(b, float(k) / maxf(n, 1))
		fxp(int(p.x), int(p.y), c)

# ================================================================================================ cabeças à mão
## Perfil 3/4 para a DIREITA (o rosto à direita). A: 21 colunas x 20 linhas; o queixo nas linhas 15–16; pescoço sai embaixo.
## A (A PRENSA): careca com uma CHAPA de aço aparafusada no alto do crânio (% = aço sombreado, p = parafuso, S = costura),
## sobrancelha pesada, nariz quebrado, barba curta grisalha, orelha amassada. O rosto é de gente: é ele que reage ao braço.
## G alça | O aro | o aro claro | L lente | l reflexo | k lente escura | r sobrancelha | e olho | w branco do olho
## D sombra da pele | K sombra funda | h luz forte | n narina | m boca | b barba | B barba escura | c barba clara | S cicatriz
const HEAD_A := [
	".......%%%hhh........",
	".....%%%%%hhhh#......",
	"....%p%%%%%hhhh##....",
	"...%%%%%p%%hhh####...",
	"...%%%%%%%%S#######..",
	"...#%%%%%%S#########.",
	"...##S%%%%S#########.",
	"...#####SS##########.",
	"...##############rrr.",
	"...#############rrrr#",
	"...####DD######Dwe###",
	"...###D##D#####DD###.",
	"...###D#D#S####D#####",
	"...####DD#S#####D##n#",
	"....B######S####DD##.",
	"....Bb#########bbmmm.",
	".....Bbbbbbbbbbbbbbc.",
	"......BBbbbbbbbbbbcc.",
	".......BBbbbbbbbbcc..",
	".........BBBBBBBB....",
]
## olhando o braço, cara fechada (o braço emperrado)
const HEAD_A_OLHA := [
	".......%%%hhh........",
	".....%%%%%hhhh#......",
	"....%p%%%%%hhhh##....",
	"...%%%%%p%%hhh####...",
	"...%%%%%%%%S#######..",
	"...#%%%%%%S#########.",
	"...##S%%%%S#########.",
	"...#####SS##########.",
	"...#############rrr#.",
	"...##############rr##",
	"...####DD######Dew###",
	"...###D##D#####DD###.",
	"...###D#D#S####D#####",
	"...####DD#S#####D##n#",
	"....B######S####DD##.",
	"....Bb#########bbmwm.",
	".....Bbbbbbbbbbbbbbc.",
	"......BBbbbbbbbbbbcc.",
	".......BBbbbbbbbbcc..",
	".........BBBBBBBB....",
]
## golpe: dente cerrado, olho no alvo
const HEAD_A_GOLPE := [
	".......%%%hhh........",
	".....%%%%%hhhh#......",
	"....%p%%%%%hhhh##....",
	"...%%%%%p%%hhh####...",
	"...%%%%%%%%S#######..",
	"...#%%%%%%S#########.",
	"...##S%%%%S#########.",
	"...#####SS##########.",
	"...##############rrr.",
	"...#############rrrr#",
	"...####DD######Drre##",
	"...###D##D#####DD###.",
	"...###D#D#S####D#####",
	"...####DD#S#####D##n#",
	"....B######S####DD##.",
	"....Bb#########bmwwm.",
	".....Bbbbbbbbbbbbbbc.",
	"......BBbbbbbbbbbbcc.",
	".......BBbbbbbbbbcc..",
	".........BBBBBBBB....",
]
const FIX_A := {"G": "d1", "O": "st1", "o": "st3", "L": "b1", "l": "b3", "k": "b0", "r": "d1", "e": "ink", "w": "cream",
	"D": "sk0", "K": "br0", "h": "sk2", "n": "br0", "m": "br0", "b": "d2", "B": "d1", "c": "g0", "S": "br0", "W": "white", "p": "st3"}

## K.O.: olho fechado, boca mole
const HEAD_A_KO := [
	".......%%%hhh........",
	".....%%%%%hhhh#......",
	"....%p%%%%%hhhh##....",
	"...%%%%%p%%hhh####...",
	"...%%%%%%%%S#######..",
	"...#%%%%%%S#########.",
	"...##S%%%%S#########.",
	"...#####SS##########.",
	"...##############rrr.",
	"...#############rrr##",
	"...####DD######Drr###",
	"...###D##D#####DD###.",
	"...###D#D#S####D#####",
	"...####DD#S#####D##n#",
	"....B######S####DD##.",
	"....Bb##########mKKm.",
	".....Bbbbbbbbbbbbbbc.",
	"......BBbbbbbbbbbbcc.",
	".......BBbbbbbbbbcc..",
	".........BBBBBBBB....",
]
## deitado de costas (K.O.): o alto da cabeça à esquerda, o rosto para CIMA (nariz, sobrancelha, olho fechado), a barba
## para a direita (o pescoço), a chapa do crânio embaixo, no chão. Desenhada à mão (girar a da guarda não lia em 1x).
const HEAD_A_DEITADO := [
	"..........##........",
	".......rr.###.......",
	".....#######n#......",
	"...######rr######...",
	"..#####hh#D#####mm..",
	".####hhhh#D####bmmbb",
	".####hhh###D###bbbbc",
	"%%###h######D##bbbbc",
	"%%%%#####DD####bbbbB",
	"%p%%%S##D##D###bbbBB",
	"%%%%%S##D##D###bbBB.",
	"%%%%%%S##DD####bBB..",
	".%%p%%%S#######BB...",
	".%%%%%%%S######.....",
	"..%%%%%%%#####......",
	"...%%%%%%%###.......",
	".....%%%%%%.........",
]
## deitado de costas, acordado (luta no chão): olho aberto olhando para cima
const HEAD_A_DEITADO_OLHO := [
	"..........##........",
	".......rrr###.......",
	".....#######n#......",
	"...######we######...",
	"..#####hh#D#####mm..",
	".####hhhh#D####bmmbb",
	".####hhh###D###bbbbc",
	"%%###h######D##bbbbc",
	"%%%%#####DD####bbbbB",
	"%p%%%S##D##D###bbbBB",
	"%%%%%S##D##D###bbBB.",
	"%%%%%%S##DD####bBB..",
	".%%p%%%S#######BB...",
	".%%%%%%%S######.....",
	"..%%%%%%%#####......",
	"...%%%%%%%###.......",
	".....%%%%%%.........",
]
## grito (entrada e comemoração): boca aberta
const HEAD_A_GRITA := [
	".......%%%hhh........",
	".....%%%%%hhhh#......",
	"....%p%%%%%hhhh##....",
	"...%%%%%p%%hhh####...",
	"...%%%%%%%%S#######..",
	"...#%%%%%%S#########.",
	"...##S%%%%S#########.",
	"...#####SS##########.",
	"...##############rrr.",
	"...##############rrrr",
	"...####DD######Drre##",
	"...###D##D#####DD###.",
	"...###D#D#S####D#####",
	"...####DD#S#####D##n#",
	"....B######S####mmm#.",
	"....Bb#########mKKKm.",
	".....Bbbbbbbbbbbbbbc.",
	"......BBbbbbbbbbbbcc.",
	".......BBbbbbbbbbcc..",
	".........BBBBBBBB....",
]

# ================================================================================================ ids das partes
const P_TANK := 1
const P_PERNA_F := 2
const P_BRACO_F := 3
const P_BOTA_F := 4
const P_QUADRIL := 5
const P_PERNA_N := 6
const P_BOTA_N := 7
const P_TRONCO := 8
const P_ARNES := 9
const P_PESCOCO := 10
const P_CABECA := 11
const P_LUVA_F := 12
const P_BRACO_N := 13
const P_COTOVELO := 14
const P_ANTEBRACO := 15
const P_PUNHO := 16
const P_OMBREIRA := 17
const P_PISTAO := 18
const P_MANGUEIRA := 19
const P_CINTO := 20
const P_EXTRA := 21
const P_EXTRA2 := 22
const P_CANO := 23
const P_AVENTAL := 24

# ================================================================================================ montagem
var giro := 0.0
func ro(v: Vector2) -> Vector2:
	return v.rotated(deg_to_rad(giro))

const PONTOS := ["hip", "hipN", "hipF", "fN", "fF", "shN", "shF", "hN", "hF", "elN", "wrN", "tk"]
## pose no espaço da amostra -> quadro da folha
func desloca(P0: Dictionary) -> Dictionary:
	var P := P0.duplicate(true)
	for k in PONTOS:
		if P.has(k):
			P[k] = (P[k] as Vector2) + OFF
	for k in ["peito", "barriga"]:
		var a: Array = P[k]
		a[0] = (a[0] as Vector2) + OFF
	var pc: Array = P.pescoco
	P.pescoco = [(pc[0] as Vector2) + OFF, (pc[1] as Vector2) + OFF]
	P.cab = (P.cab as Vector2i) + Vector2i(int(OFF.x), int(OFF.y))
	for k in ["fx_queda", "poeira", "estalo"]:
		if P.has(k):
			P[k] = (P[k] as Vector2) + OFF
	return P

## gira as linhas da cabeça de 90 em 90° no sentido anti-horário (q = 1: a nuca vai para baixo, o rosto para cima)
func gira_rows(rows: Array, q: int) -> Array:
	var r := rows
	for _k in posmod(q, 4):
		var w := 0
		for s: String in r:
			w = maxi(w, s.length())
		var nr := []
		for c in range(w - 1, -1, -1):
			var line := ""
			for s: String in r:
				line += s[c] if c < s.length() else "."
			nr.append(line)
		r = nr
	return r

var aN_ult := []
var aF_ult := []
var head_rect := Rect2i()

func build(P0: Dictionary) -> void:
	reset()
	var P := desloca(P0)
	giro = float(P.get("giro", 0.0))
	var hip: Vector2 = P.hip
	var lamp: String = P.get("lamp", "gr3")
	if P.jam:
		lamp = "r3"
	# ---- costas: compressor (deitado ele aparece por baixo das costas: desenhado depois do tronco)
	if not P.get("tank_front", false):
		tanque(P)
	# ---- perna de lá
	var kF: Array = ik(P.hipF, P.fF, COXA, CANELA, float(P.get("kF", 1.0)))
	cap(P_PERNA_F, P.hipF, kF[0], 8.5, 6.5, "pants")
	cap(P_PERNA_F, kF[0], kF[1], 6.5, 5.0, "pants")
	bota(P_BOTA_F, kF[1], P.calcF, float(P.get("botaF", 0.0)))
	# ---- braço de gente (o de lá)
	var aF: Array = ik(P.shF, P.hF, BR_H, AB_H, P.sF)
	if P.get("far", "back") == "back":
		braco_far(P, aF)
	# ---- quadril e perna de cá
	ell(P_QUADRIL, hip + ro(V(0, 1)), V(13, 7.5), giro, "pants")
	var kN: Array = ik(P.hipN, P.fN, COXA, CANELA, float(P.get("kN", 1.0)))
	cap(P_PERNA_N, P.hipN, kN[0], 9.0, 7.0, "pants")
	cap(P_PERNA_N, kN[0], kN[1], 7.0, 5.5, "pants")
	bota(P_BOTA_N, kN[1], P.calcN, float(P.get("botaN", 0.0)))
	# ---- tronco
	var peito: Array = P.peito
	var bar: Array = P.barriga
	ell(P_TRONCO, bar[0], bar[1], giro, "skin")
	ell(P_TRONCO, peito[0], peito[1], peito[2], "skin")
	# massas desenhadas à mão por pose (trapézio e dorso quando ele se inclina, barriga deitado)
	for e in P.get("extra_tronco", []):
		ell(P_TRONCO, (e[0] as Vector2) + OFF, e[1], e[2], "skin")
	cap(P_TRONCO, P.shN + ro(V(2, -1)), P.shF + ro(V(-2, -1)), 5.5, 5.0, "skin")
	cap(P_TRONCO, P.shN + ro(V(0, 2)), bar[0] + ro(V(-8, 4)), 6.0, 6.0, "skin")
	cap(P_CINTO, hip + ro(V(-13, -6)), hip + ro(V(12, -7)), 2.2, 2.2, "leather")
	# ---- avental de couro de fundição e arnês do braço por cima
	var pcv: Vector2 = peito[0]
	var bv: Vector2 = bar[0]
	poly(P_AVENTAL, [pcv + ro(V(-2, -9)), pcv + ro(V(12, -7)), pcv + ro(V(15, 4)), bv + ro(V(14, 6)), hip + ro(V(15, 11)),
		hip + ro(V(-2, 12)), bv + ro(V(-4, 2)), pcv + ro(V(-4, 2))], "apron")
	cap(P_AVENTAL, pcv + ro(V(-1, -8)), (P.pescoco as Array)[0] + ro(V(-4, 0)), 1.2, 1.2, "apron")
	cap(P_ARNES, P.shN + ro(V(-3, 4)), bv + ro(V(-11, 3)), 2.0, 2.0, "leather")
	cap(P_ARNES, P.shN + ro(V(-4, 9)), pcv + ro(V(-14, 5)), 1.6, 1.6, "leather")
	for e in P.get("extra_avental", []):
		ell(P_AVENTAL, (e[0] as Vector2) + OFF, e[1], e[2], "apron")
	if P.get("tank_front", false):
		tanque(P)
	# ---- pescoço e cabeça
	var pc: Array = P.pescoco
	cap(P_PESCOCO, pc[0], pc[1], 5.5, 5.0, "skin")
	var hrows: Array = {"guarda": HEAD_A, "olha": HEAD_A_OLHA, "golpe": HEAD_A_GOLPE, "ko": HEAD_A_KO, "grita": HEAD_A_GRITA, "deitado": HEAD_A_DEITADO, "deitado_olho": HEAD_A_DEITADO_OLHO}[P.head]
	hrows = gira_rows(hrows, int(P.get("head_rot", 0)))
	head(P_CABECA, hrows, P.cab, FIX_A, "steel")
	head_rect = Rect2i(P.cab, Vector2i((hrows[0] as String).length(), hrows.size()))
	if P.get("far", "back") in ["mid", "front"]:
		braco_far(P, aF)
	# ---- braço de metal (o de cá)
	var aN: Array = ik(P.shN, P.hN, BR_M, AB_M, P.sN)
	if P.has("elN"):
		aN = [P.elN, P.wrN]
	var el: Vector2 = aN[0]
	var wr: Vector2 = aN[1]
	var du: Vector2 = (el - P.shN).normalized()
	var dfa: Vector2 = (wr - el).normalized()
	var fist: Vector2 = wr + dfa * 5.0
	cap(P_BRACO_N, P.shN, el, 6.5, 5.5, "dsteel")
	ell(P_COTOVELO, el, V(5.5, 5.5), 0, "steel")
	cap(P_ANTEBRACO, el + dfa * 2.0, wr, 6.0, 7.0, "steel")
	boxr(P_PUNHO, fist, dfa, 6.0, 7.5, 2.5, "steel")
	ell(P_OMBREIRA, P.shN + ro(V(0, -2)), V(10.5, 8.5), -12.0 + giro, "steel")
	# pistão do cotovelo: por fora da dobra
	var nout: Vector2 = (el - (P.shN + wr) * 0.5).normalized()
	if nout.length() < 0.5:
		nout = du.orthogonal()
	var p1: Vector2 = P.shN.lerp(el, 0.3) + nout * 6.0
	var p2: Vector2 = el.lerp(wr, 0.55) + nout * 5.5
	var pm: Vector2 = p1.lerp(p2, 0.55 if not P.tique else 0.48)
	cap(P_PISTAO, p1, pm, 2.6, 2.6, "dsteel")
	cap(P_PISTAO, pm, p2, 1.3, 1.3, "chrome")
	ell(P_PISTAO, p2, V(2, 2), 0, "dsteel")
	ell(P_PISTAO, p1, V(2, 2), 0, "dsteel")
	# mangueira do compressor ao ombro
	var t0: Vector2 = P.tk + ro(V(1, -4))
	var hp := [t0, t0.lerp(P.shN, 0.33) + ro(V(0, -6)), t0.lerp(P.shN, 0.66) + ro(V(0, -7)), P.shN + ro(V(-2, -7))]
	for k in hp.size() - 1:
		cap(P_MANGUEIRA, hp[k], hp[k + 1], 1.6, 1.6, "rubber")
	if P.get("far", "back") == "front":
		luva_far(aF)
	# polegar do punho de prensa
	cap(P_PUNHO, fist - dfa * 3.0 - dfa.orthogonal() * 6.0, fist + dfa * 1.0 - dfa.orthogonal() * 7.0, 2.2, 2.0, "steel")
	aN_ult = aN
	aF_ult = aF
	shade()
	contatos()
	desgaste(7)
	recorte()
	detalhes(P, aN, aF, kN, kF, lamp, nout)

func tanque(P: Dictionary) -> void:
	cap(P_TANK, P.tk, P.tk + ro(V(2, 23)), 5.5, 5.5, "dsteel")
	ell(P_TANK, P.tk + ro(V(1, -6)), V(2, 2.5), giro, "chrome")

func braco_far(P: Dictionary, aF: Array) -> void:
	cap(P_BRACO_F, P.shF, aF[0], 5.5, 4.5, "skin")
	cap(P_BRACO_F, aF[0], aF[1], 4.5, 4.0, "skin")
	luva_far(aF)

func luva_far(aF: Array) -> void:
	var dF: Vector2 = (aF[1] - aF[0]).normalized()
	cap(P_LUVA_F, aF[1] - dF * 3.0, aF[1] - dF * 1.0, 4.2, 4.2, "glove")
	boxr(P_LUVA_F, aF[1] + dF * 2.0, dF, 4.8, 5.0, 2.5, "glove")

## bota: ang gira a bota em volta do tornozelo (−90 = bico para cima, deitado; 60 = bico para baixo, no ar)
func bota(id: int, ank: Vector2, calc: float, ang := 0.0) -> void:
	var m := "boot"
	var rr := func(v: Vector2) -> Vector2: return ank + v.rotated(deg_to_rad(ang))
	if calc > 0.5:
		var toe := ank + V(8, 6)
		cap(id, ank + V(-2, 0), toe, 4.5, 3.0, m)
		cap(id, toe + V(-4, 0), toe + V(2, 0), 2.6, 2.6, m)
	else:
		cap(id, rr.call(V(0, -1)), rr.call(V(0, 3)), 4.6, 4.6, m)
		poly(id, [rr.call(V(-5, 0)), rr.call(V(5, 0)), rr.call(V(11, 3)), rr.call(V(12, 7)), rr.call(V(-5, 7))], m)

## luz de recorte: o alto de cada peça de metal (com o fundo logo acima) sobe um tom; destaca o aço da plateia
func recorte() -> void:
	var muda := {}
	for y in range(1, H):
		for x in W:
			var i := y * W + x
			if lab[i] == 0 or not mat[i] in ["steel", "dsteel"]:
				continue
			if lab[i - W] == 0 and outc[i] != "ink":
				muda[i] = ramp_step(outc[i], 1)
	for i in muda:
		outc[i] = muda[i]

func detalhes(P: Dictionary, aN: Array, aF: Array, kN: Array, kF: Array, lamp: String, nout: Vector2) -> void:
	var el: Vector2 = aN[0]
	var wr: Vector2 = aN[1]
	var dfa: Vector2 = (wr - el).normalized()
	var fist: Vector2 = wr + dfa * 5.0
	var sh: Vector2 = P.shN
	# solas de borracha e biqueira de aço (só com a bota no chão)
	for kk in [kF, kN]:
		var ank: Vector2 = kk[1]
		var ang := float(P.get("botaF" if kk == kF else "botaN", 0.0))
		var calc: float = P.calcF if kk == kF else P.calcN
		if ang == 0.0 and calc < 0.5 and ank.y > GY - 12:
			for x in range(int(ank.x) - 6, int(ank.x) + 14):
				for y in range(GY - 1, GY + 1):
					px(x, y, "ink")
		if kk == kN and ang == 0.0 and calc < 0.5:
			pv(ank + V(10, 3), "st2"); pv(ank + V(11, 4), "st1"); pv(ank + V(9, 3), "st1")
		# cadarço: dois pontos claros no peito do pé
		if calc < 0.5:
			var rr := func(v: Vector2) -> Vector2: return ank + v.rotated(deg_to_rad(ang))
			pv(rr.call(V(2, 1)), "br2"); pv(rr.call(V(4, 2)), "br2")
	# ombreira: borda com listras de perigo, rebites, luz-piloto
	listras(P_OMBREIRA, sh + ro(V(-9, 4)), sh + ro(V(10, 1)), 2.2)
	for p in [V(-6, -5), V(0, -7), V(6, -6)]:
		rebite(sh + ro(p), P_OMBREIRA)
	var lp: Vector2 = sh + ro(V(4, -2))
	var l2 := {"gr3": "gr2", "r3": "r2", "d2": "d1", "r1": "r0"}
	pv(lp, lamp, P_OMBREIRA); pv(lp + V(1, 0), lamp, P_OMBREIRA)
	pv(lp + V(0, 1), l2.get(lamp, "d1"), P_OMBREIRA); pv(lp + V(1, 1), l2.get(lamp, "d1"), P_OMBREIRA)
	# antebraço: junta de chapa e rebites
	var nfa := dfa.orthogonal()
	linha(el.lerp(wr, 0.45) + nfa * 6, el.lerp(wr, 0.45) - nfa * 6, "d1", P_ANTEBRACO)
	for t in [0.2, 0.7, 0.95]:
		rebite(el.lerp(wr, t) - nfa * 3.5, P_ANTEBRACO)
		rebite(el.lerp(wr, t) + nfa * 3.5, P_ANTEBRACO)
	# placa da usina no tanque
	var tp: Vector2 = P.tk + ro(V(-2, 9))
	for yy in 3:
		for xx in 5:
			pv(tp + ro(V(xx, yy)), "y0" if (xx + yy) % 4 != 0 or yy == 1 else "ink", P_TANK)
	pv(tp + ro(V(1, 1)), "ink", P_TANK); pv(tp + ro(V(3, 1)), "ink", P_TANK)
	# punho: dedos e nós
	for k in [-3, 0, 3]:
		linha(fist + nfa * float(k) + dfa * 1.0, fist + nfa * float(k) + dfa * 5.0, "d1", P_PUNHO)
	linha(fist - dfa * 2.0 + nfa * 6, fist - dfa * 2.0 - nfa * 6, "d2", P_PUNHO)
	# braço de cima: anel
	var du: Vector2 = (el - sh).normalized()
	linha(sh.lerp(el, 0.62) + du.orthogonal() * 6, sh.lerp(el, 0.62) - du.orthogonal() * 6, "ink", P_BRACO_N)
	# tanque: cintas de cobre
	for t in [0.25, 0.75]:
		var c: Vector2 = (P.tk as Vector2).lerp(P.tk + ro(V(2, 23)), t)
		linha(c + ro(V(-6, 0)), c + ro(V(6, 0)), "br2", P_TANK)
		pv(c + ro(V(-2, 0)), "br3", P_TANK)
	# fivela do arnês
	var fv: Vector2 = sh + ro(V(8, 13))
	for o in [V(0, 0), V(1, 0), V(0, 1), V(1, 1)]:
		pv(fv + o, "st3" if o.y == 0 else "st1", P_ARNES)
	# cicatrizes de queimadura onde o arnês encosta
	for p in [V(6, 9), V(8, 11), V(10, 10), V(11, 13)]:
		pv(sh + ro(p + V(2, -6)), "sk0", P_TRONCO)
	# avental: bainha pespontada, dobra, marcas de queimado
	var pc: Vector2 = (P.peito as Array)[0]
	var hp0: Vector2 = P.hip
	linha(hp0 + ro(V(-1, 10)), hp0 + ro(V(14, 9)), "br0", P_AVENTAL)
	pesponto(P_AVENTAL, "br2")
	linha(hp0 + ro(V(4, 1)), hp0 + ro(V(5, 9)), "br0", P_AVENTAL)
	linha(hp0 + ro(V(5, 1)), hp0 + ro(V(6, 8)), "br2", P_AVENTAL)
	for p in [V(4, 2), V(6, 5), V(9, 1), V(3, 12), V(10, 16)]:
		pv(pc + ro(p), "d1", P_AVENTAL)
	pv(pc + ro(V(5, 3)), "br0", P_AVENTAL)
	# costas: escápula
	linha(pc + ro(V(-12, -4)), pc + ro(V(-8, 6)), "sk0", P_TRONCO)
	linha(pc + ro(V(-6, -6)), pc + ro(V(-4, -2)), "sk2", P_TRONCO)
	# calça: costura lateral (do quadril ao tornozelo, do lado de cá), bolso, vincos atrás do joelho, remendo
	for kk in [[P.hipN, kN, P_PERNA_N], [P.hipF, kF, P_PERNA_F]]:
		var hpp: Vector2 = kk[0]
		var kn: Array = kk[1]
		var idp: int = kk[2]
		var n1: Vector2 = ((kn[0] as Vector2) - hpp).normalized().orthogonal()
		var n2: Vector2 = ((kn[1] as Vector2) - (kn[0] as Vector2)).normalized().orthogonal()
		linha(hpp.lerp(kn[0], 0.35) - n1 * 2.0, kn[0] - n1 * 1.5, "b0", idp)
		linha(kn[0] - n2 * 1.5, kn[0].lerp(kn[1], 0.8) - n2 * 1.5, "b0", idp)
	pv(kN[0] + V(-4, -10), "b0", P_PERNA_N)
	linha(kN[0] + V(-6, -12), kN[0] + V(0, -13), "b0", P_PERNA_N)
	linha(kF[0] + V(-2, -1), kF[0] + V(3, -1), "d1", P_PERNA_F)
	for kk in [kF, kN]:
		var kn: Vector2 = kk[0]
		var idp := P_PERNA_F if kk == kF else P_PERNA_N
		pv(kn + V(-4, 1), "ink", idp); pv(kn + V(-5, 2), "d1", idp); pv(kn + V(-3, 3), "d1", idp)
		pv(kn + V(2, -5), "b1", idp); pv(kn + V(3, -6), "b1", idp)
	linha(P.hip + ro(V(-2, 4)), P.hip + ro(V(4, 8)), "d1", P_QUADRIL)
	# luva de raspa: punho costurado e o nó dos dedos claro
	var dF2: Vector2 = (aF[1] - aF[0]).normalized()
	var hF2: Vector2 = aF[1] + dF2 * 2.0
	linha(hF2 - dF2 * 1.5 + dF2.orthogonal() * 4, hF2 - dF2 * 1.5 - dF2.orthogonal() * 4, "br1", P_LUVA_F)
	pv(hF2 + dF2 * 3.0 - dF2.orthogonal() * 2.0, "y1", P_LUVA_F)
	# ---- efeitos
	if P.tique and not P.golpe:
		vapor(P.tk + ro(V(0, -12)), 3.4, 3)
		vapor(P.tk + ro(V(-5, -17)), 2.0, 8)
	if P.golpe:
		vapor(P.tk + ro(V(-3, -12)), 3.8, 4)
		vapor(P.tk + ro(V(-11, -9)), 2.6, 5)
		for k in 4:
			var y0 := int(fist.y) - 6 + k * 4
			traco_fx(V(fist.x - 26 - k * 3, y0), V(fist.x - 14 - k * 2, y0), "g3" if k % 2 == 0 else "cream")
	if P.jam:
		por_cima = true
		vapor(el + nout * 7.0 + V(2, 2), 4.2, 6)
		vapor(el + V(9, -3), 2.6, 7)
		faisca(el + nout * 3.0, 13, 11, 10.0)
		por_cima = false
		if P.get("bate", true):
			var hpj: Vector2 = aF[1] + V(1, -6)
			for a in [-2.3, -1.6, -0.9]:
				var dv := Vector2.from_angle(a)
				traco_fx(hpj + dv * 5.0, hpj + dv * 8.0, "white")
	if P.get("trava", false):
		# o instante em que trava: faísca curta no cotovelo, por cima
		por_cima = true
		faisca(el + nout * 3.0, 7, 13, 7.0)
		por_cima = false
	# efeitos de pose (entrada e K.O.): vapor solto, rastro de queda, poeira, estalo no chão
	for vv in P.get("vapores", []):
		var a: Array = vv
		vapor((a[0] as Vector2) + OFF, a[1], a[2])
	if P.has("fx_queda"):
		var q: Vector2 = P.fx_queda
		for k in 5:
			var x0 := q.x - 18.0 + k * 9.0
			traco_fx(V(x0, q.y - 10 - (k % 2) * 6), V(x0, q.y - 26 - (k % 2) * 6), "g3" if k % 2 == 0 else "cream")
	if P.has("poeira"):
		poeira(P.poeira, float(P.get("poeira_l", 30.0)), 21)
	if P.has("estalo"):
		var e: Vector2 = P.estalo
		for a in [[-14, 1], [-8, 2], [-3, 1], [4, 2], [10, 1], [15, 2]]:
			fxp(int(e.x) + a[0], GY + 1 + a[1], "ink")
			fxp(int(e.x) + a[0] + 1, GY + 1 + a[1], "d1")
		for a in [-1.0, 1.0]:
			traco_fx(e + V(a * 8, -3), e + V(a * 16, -9), "cream")
			traco_fx(e + V(a * 11, 0), e + V(a * 20, -3), "white")

## pesponto: pontinhos claros a 2 px da borda da peça, um sim, um não
func pesponto(id: int, c: String) -> void:
	var d := dist_field(mask_id(id))
	for y in H:
		for x in W:
			var i := y * W + x
			if lab[i] == id and d[i] > 1.8 and d[i] < 2.8 and (x + y) % 3 == 0:
				outc[i] = c

## poeira no chão: nuvens baixas para os dois lados
func poeira(c: Vector2, larg: float, seed: int) -> void:
	for k in 6:
		var lado := -1.0 if k % 2 == 0 else 1.0
		var dx := lado * (larg * 0.25 + larg * 0.6 * hashf(k, 1, seed))
		var r := 2.2 + 2.2 * hashf(k, 2, seed)
		vapor(V(c.x + dx, GY - r * 0.6), r, seed + k)

## desgaste preso à peça: riscos claros curtos, ferrugem escorrendo nas bordas de baixo; reflexo quente embaixo
func desgaste(seed: int) -> void:
	var muda := {}
	for y in H:
		for x in W:
			var i := y * W + x
			if lab[i] == 0 or not mat[i] in ["steel", "dsteel"]:
				continue
			var id := lab[i]
			var c0: Vector2 = cen_id.get(id, Vector2.ZERO)
			var lx := x - int(round(c0.x))
			var ly := y - int(round(c0.y))
			var below := idat(x, y + 1)
			var c := outc[i]
			if below != id and c != "ink":
				var h := hashf(lx, ly, seed + id)
				if h < 0.18:
					muda[i] = "br0" if hashf(lx, ly, seed + 1) < 0.5 else "br1"
					if inb(x, y - 1) and lab[i - W] == id and hashf(lx, ly, seed + 2) < 0.4:
						muda[i - W] = "br1" if outc[i - W] != "ink" else "ink"
				elif h > 0.62 and below == 0:
					# reflexo quente do chão de lona iluminado, na borda de baixo do aço
					muda[i] = "br2" if c in ["st0", "st1", "d2"] else c
			elif hashf(lx, ly, seed + 3) < 0.03 and c in ["st0", "st1", "d2"]:
				muda[i] = ramp_step(c, 1)
				if inb(x + 1, y - 1) and lab[i - W + 1] == id:
					muda[i - W + 1] = ramp_step(outc[i - W + 1], 1)
	for i in muda:
		outc[i] = muda[i]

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
	# efeitos por cima do corpo (vapor e faísca do cotovelo emperrado), com contorno escuro onde encostam no corpo
	for k in fx_top:
		var p: Vector2i = k
		im.set_pixel(p.x, p.y, L.col(fx_top[k]))
	return im

func silhueta(im: Image) -> Image:
	var s := Image.create_empty(W, H, false, Image.FORMAT_RGBA8)
	for y in H:
		for x in W:
			if lab[y * W + x] != 0:
				s.set_pixel(x, y, L.col("ink"))
	return s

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

